import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../configuracion/escala_texto.dart';
import '../modelos/cliente.dart';
import '../modelos/comentario.dart';
import '../modelos/historial_reporte.dart';
import '../modelos/notificacion_app.dart';
import '../modelos/reporte.dart';
import '../modelos/sesion_usuario.dart';
import '../servicios/servicio_almacenamiento.dart';
import '../servicios/servicio_api.dart';
import '../servicios/servicio_local.dart';
import '../servicios/servicio_fotos.dart';
import '../servicios/servicio_notificaciones.dart';

class ControladorApp extends ChangeNotifier {
  ControladorApp({ServicioApi? api}) : _api = api ?? ServicioApi();

  final ServicioApi _api;
  final ServicioAlmacenamiento _almacenamiento =
      ServicioAlmacenamiento.instancia;
  final ServicioLocal _local = ServicioLocal.instancia;
  StreamSubscription<List<ConnectivityResult>>? _red;
  bool _sincronizando = false;
  bool _comprobandoConexion = false;
  bool? _ultimaConexionConocida;
  Timer? _sondeoConexion;
  Timer? _sondeoAvisos;
  bool _consultandoAvisos = false;
  DateTime? _ultimoRefrescoOnline;

  // ===== AVISOS LOCALES VISIBLES EN EL MENÚ =====
  String? ultimoAvisoConexion;
  int secuenciaAvisoConexion = 0;
  bool requiereReautenticacion = false;

  SesionUsuario? sesion;
  Cliente? cliente;
  List<Reporte> reportes = [];
  List<Comentario> comentarios = [];
  final List<NotificacionApp> _notificaciones = [];
  List<ReporteEnCola> colaReportes = [];
  List<EvidenciaEnCola> colaEvidencias = [];
  List<AvisoLocal> avisos = [];
  bool servidorDisponible = false;
  bool ultimoReporteEnCola = false;
  String ultimoResultadoReporte = '';
  bool get sincronizando => _sincronizando;
  int get cantidadEnCola =>
      colaReportes.where((r) => r.estado == 'pendiente').length;
  int get cantidadFotosPendientes => colaEvidencias.length;

  bool temaOscuro = false;
  double escalaTexto = EscalaTexto.normal;
  bool inicializado = false;
  bool cargando = false;
  String? ultimoError;

  bool get autenticado => sesion != null;
  String get servidor => _api.baseUrl;
  List<NotificacionApp> get notificaciones =>
      List.unmodifiable(_notificaciones.reversed);
  int get notificacionesNoLeidas =>
      _notificaciones.where((n) => !n.leida).length;

  int get totalReportes => reportes.length;
  int get pendientes => _conteoEstado('Pendiente');
  int get atendidos => _conteoEstado('Atendido');
  int get solucionados => _conteoEstado('Solucionado');

  // ===== INICIO RÁPIDO: SESIÓN GUARDADA INCLUSO SIN INTERNET =====
  Future<void> inicializar() async {
    temaOscuro = await _almacenamiento.leerTemaOscuro();
    escalaTexto = await _almacenamiento.leerEscalaTexto();
    sesion = await _almacenamiento.leerSesion();
    _api.token = await _almacenamiento.leerToken();
    _api.refreshToken = await _almacenamiento.leerRefreshToken();
    _api.onCredencialesRenovadas = (token, refresh) async {
      await _almacenamiento.guardarToken(token);
      await _almacenamiento.guardarRefreshToken(refresh);
      requiereReautenticacion = false;
      notifyListeners();
    };

    if (sesion?.rol != 'Cliente') sesion = null;
    if (sesion != null) await _cargarCache();

    // Connectivity indica el tipo de red, no garantiza internet real.
    // Confirmamos la conexión mediante la API de alwaysdata.
    _red = Connectivity().onConnectivityChanged.listen((_) {
      unawaited(comprobarConexion());
    });
    _sondeoConexion = Timer.periodic(const Duration(seconds: 35), (_) {
      unawaited(comprobarConexion());
    });

    // ======================================================
    // AVISOS NUEVOS: CONSULTA LIGERA CADA 60 SEGUNDOS
    // Solo mientras Flutter está ejecutándose y hay sesión.
    // ======================================================
    _sondeoAvisos = Timer.periodic(const Duration(seconds: 60), (_) {
      if (sesion != null && servidorDisponible && !requiereReautenticacion) {
        unawaited(_actualizarAvisos());
      }
    });

    inicializado = true;
    notifyListeners();
    unawaited(comprobarConexion());
  }

  // ===== DETECCIÓN REAL Y SINCRONIZACIÓN AL RECONECTAR =====
  Future<void> comprobarConexion() async {
    if (_comprobandoConexion) return;
    _comprobandoConexion = true;
    bool disponible = false;
    try {
      await _api.probarConexion();
      disponible = true;
    } catch (_) {
      disponible = false;
    }
    try {
      final anterior = _ultimaConexionConocida;
      _ultimaConexionConocida = disponible;
      servidorDisponible = disponible;
      if (anterior != null && anterior != disponible && sesion != null) {
        ultimoAvisoConexion = disponible
            ? 'Se ha restaurado la conexión. Enviando reportes pendientes.'
            : 'Se ha perdido la conexión. Puedes seguir usando la aplicación.';
        secuenciaAvisoConexion++;
        _agregarNotificacion(
          disponible ? 'Conexión restablecida' : 'Sin conexión',
          ultimoAvisoConexion!,
        );
      }
      notifyListeners();
      if (!disponible || sesion == null) return;

      // Evitar descargar el historial completo cada 35 segundos si nada
      // cambió. Siempre sincronizar al reconectar o si hay pendientes.
      final cambioDeRed = anterior != disponible;
      final haceFaltaActualizar =
          _ultimoRefrescoOnline == null ||
          DateTime.now().difference(_ultimoRefrescoOnline!) >
              const Duration(minutes: 5);
      if (!cambioDeRed &&
          cantidadEnCola == 0 &&
          cantidadFotosPendientes == 0 &&
          !requiereReautenticacion &&
          !haceFaltaActualizar)
        return;

      // La sesión visible no se elimina por una respuesta de la API.
      // Si el token venció, ServicioApi intenta renovarlo en silencio.
      try {
        final actual = await _api.sesionActual();
        if (actual.rol != 'Cliente' || actual.idUsuario != sesion!.idUsuario) {
          requiereReautenticacion = true;
          notifyListeners();
          return;
        }
        requiereReautenticacion = false;
        sesion = actual;
        await _almacenamiento.guardarSesion(actual);
        await sincronizarPendientes();
        if (sesion != null) await _cargarDatos(notificarCambios: true);
        _ultimoRefrescoOnline = DateTime.now();
      } on ExcepcionApi catch (e) {
        if (e.codigo == 401 || e.codigo == 403) {
          requiereReautenticacion = true;
          // Los reportes se quedan intactos en SQLite.
          notifyListeners();
        }
      } catch (_) {
        // La conexión puede fallar durante la comprobación.
      }
    } finally {
      _comprobandoConexion = false;
    }
  }

  Future<void> _cargarCache() async {
    if (sesion == null) return;
    final id = sesion!.idUsuario;
    colaReportes = await _local.cola(id);
    colaEvidencias = await _local.evidencias(id);
    avisos = await _local.leerAvisos(id);
    final anteriores = await _local.leerReportes(id);
    reportes = anteriores.map(Reporte.fromJson).toList();
    comentarios = [];
    cliente = await _local.leerPerfil(id);
    notifyListeners();
  }

  Future<String?> iniciarSesion(String usuario, String contrasena) async {
    if (usuario.trim().isEmpty || contrasena.isEmpty) {
      return 'Escribe tu usuario y contraseña.';
    }
    _cambiarCarga(true);
    final sesionAnterior = sesion;
    final tokenAnterior = _api.token;
    final refreshAnterior = _api.refreshToken;
    try {
      final resultado = await _api.iniciarSesion(usuario.trim(), contrasena);
      // Si hay reportes guardados, impedir cambiar de cuenta accidentalmente.
      if (sesionAnterior != null &&
          resultado.sesion.idUsuario != sesionAnterior.idUsuario) {
        _api.token = tokenAnterior;
        _api.refreshToken = refreshAnterior;
        return 'Esta sesión pertenece a otra cuenta. Cierra sesión antes de cambiar de usuario.';
      }
      if (resultado.sesion.rol != 'Cliente') {
        _api.token = null;
        return 'Esta aplicación permite iniciar sesión únicamente a clientes.';
      }
      sesion = resultado.sesion;
      await _almacenamiento.guardarToken(resultado.token);
      if (resultado.refreshToken.isNotEmpty) {
        await _almacenamiento.guardarRefreshToken(resultado.refreshToken);
      } else {
        await _almacenamiento.eliminarRefreshToken();
      }
      await _almacenamiento.guardarSesion(resultado.sesion);
      requiereReautenticacion = false;
      _ultimaConexionConocida = true;
      servidorDisponible = true;
      await _cargarCache();
      try {
        await _cargarDatos(notificarCambios: false);
      } catch (_) {
        servidorDisponible = false;
      }
      await sincronizarPendientes();
      _agregarNotificacion(
        'Sesión iniciada',
        'Bienvenido a SAP Ocosingo, ${cliente?.nombre ?? sesion!.usuario}.',
      );
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  Future<String?> activarCuenta({
    required int idCliente,
    required String telefono,
    required DateTime fechaNacimiento,
    required String usuario,
    required String contrasena,
    required String correo,
  }) async {
    _cambiarCarga(true);
    try {
      await _api.activarCuenta(
        idCliente: idCliente,
        telefono: telefono.trim(),
        fechaNacimiento: fechaNacimiento.toIso8601String().split('T').first,
        usuario: usuario.trim(),
        correo: correo.trim(),
        contrasena: contrasena,
      );
      // La verificación se completa desde el correo; NO abrir sesión aquí.
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  Future<void> cerrarSesion() async {
    try {
      if (autenticado) await _api.cerrarSesion();
    } catch (_) {
      _api.token = null;
    }
    await _almacenamiento.eliminarToken();
    await _almacenamiento.eliminarRefreshToken();
    await _almacenamiento.eliminarSesion();
    _api.refreshToken = null;
    requiereReautenticacion = false;
    _ultimaConexionConocida = null;
    _ultimoRefrescoOnline = null;
    sesion = null;
    cliente = null;
    reportes = [];
    comentarios = [];
    colaReportes = [];
    colaEvidencias = [];
    avisos = [];
    servidorDisponible = false;
    _notificaciones.clear();
    notifyListeners();
  }

  Future<String?> refrescarTodo() async {
    if (!autenticado) return 'No existe una sesión activa.';
    _cambiarCarga(true);
    try {
      await sincronizarPendientes();
      await _cargarDatos(notificarCambios: true);
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  Future<String?> actualizarPerfil(Cliente actualizado) async {
    _cambiarCarga(true);
    try {
      cliente = await _api.actualizarPerfil(actualizado);
      if (sesion != null && cliente != null) {
        await _local.guardarPerfil(sesion!.idUsuario, cliente!);
      }
      _agregarNotificacion(
        'Perfil actualizado',
        'Tus datos de contacto se actualizaron correctamente.',
      );
      notifyListeners();
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  /// Se escribe en SQLite ANTES de intentar el envío; la cola sobrevive a cierres
  /// de la aplicación y a una conexión que falle a mitad de la solicitud.
  Future<String?> crearReporte({
    required String tipo,
    required String descripcion,
    required String ubicacion,
    String? referencia,
    double? latitud,
    double? longitud,
    required List<String> fotosLocales,
  }) async {
    if (fotosLocales.isEmpty || fotosLocales.length > 4) {
      return 'Agrega de 1 a 4 fotografías de evidencia.';
    }
    final actual = sesion;
    if (actual == null)
      return 'Inicia sesión por lo menos una vez con internet.';
    if (cantidadEnCola >= 3) {
      return 'Ya tienes tres reportes esperando envío en este dispositivo.';
    }
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final localesHoy = colaReportes
        .where((r) => !r.creado.isBefore(hoy))
        .length;
    final enviadosHoy = reportes.where((r) => !r.fecha.isBefore(hoy)).length;
    if (localesHoy + enviadosHoy >= 3) {
      return 'Has alcanzado el límite de tres reportes de hoy. Revisa los existentes.';
    }
    if (reportes
            .where((r) => ['Pendiente', 'Atendido'].contains(r.estado))
            .length >=
        5) {
      return 'Tienes cinco incidencias activas. Revisa su seguimiento antes de crear otra.';
    }
    if (colaReportes.any(
      (r) =>
          r.estado == 'pendiente' &&
          r.datos['tipo_rep'] == tipo &&
          r.datos['dom_rep_1'] == ubicacion.trim(),
    )) {
      return 'Ya tienes un reporte de este tipo y ubicación pendiente de envío.';
    }

    _cambiarCarga(true);
    try {
      final nuevo = Reporte(
        idReporte: 0,
        idCliente: actual.idCliente,
        tipo: tipo,
        descripcion: descripcion.trim(),
        ubicacion: ubicacion.trim(),
        referencia: referencia?.trim().isEmpty == true
            ? null
            : referencia?.trim(),
        fecha: ahora,
        estado: 'Pendiente',
        latitud: latitud,
        longitud: longitud,
      );
      final id = _nuevoIdPeticion();
      final pendiente = ReporteEnCola(
        id: id,
        idUsuario: actual.idUsuario,
        creado: ahora,
        datos: {
          ...nuevo.toJson(),
          'client_request_id': id,
          '_fotos_locales': fotosLocales,
        },
        estado: 'pendiente',
      );
      if (!await _local.guardarPendiente(pendiente)) {
        return 'Solo se permiten tres reportes en espera de envío.';
      }
      colaReportes = await _local.cola(actual.idUsuario);
      notifyListeners();
      await sincronizarPendientes();
      final enCola = colaReportes.where((e) => e.id == id).toList();
      ultimoReporteEnCola = enCola.isNotEmpty;
      ultimoResultadoReporte = !ultimoReporteEnCola
          ? (colaEvidencias.isEmpty
                ? 'Enviado correctamente a SAP Ocosingo.'
                : 'Reporte recibido. Las fotografías permanecen pendientes de envío.')
          : enCola.first.estado == 'requiere_revision'
          ? 'No se pudo aceptar el reporte. Revisa el motivo en Mis reportes.'
          : 'Guardado en este teléfono. Pendiente de envío; aún no tiene folio oficial.';
      if (ultimoReporteEnCola && enCola.first.estado == 'pendiente') {
        _agregarNotificacion(
          'Reporte guardado sin enviar',
          'Se intentará enviar cuando la aplicación vuelva a tener conexión.',
        );
      }
      notifyListeners();
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  String _nuevoIdPeticion() {
    final rng = Random.secure();
    final b = List<int>.generate(16, (_) => rng.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final hex = b.map((i) => i.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<void> sincronizarPendientes() async {
    if (sesion == null || _sincronizando || _api.token == null) return;
    _sincronizando = true;
    notifyListeners();
    try {
      final idUsuario = sesion!.idUsuario;
      final lista = await _local.cola(idUsuario);
      for (final r in lista.where((e) => e.estado == 'pendiente')) {
        try {
          // ===== REPORTE + FOTOS EN DOS ETAPAS =====
          // Se omiten las rutas internas del teléfono en la petición JSON.
          final datosServidor = Map<String, dynamic>.from(r.datos)
            ..remove('_fotos_locales');
          final fotos =
              (r.datos['_fotos_locales'] as List?)
                  ?.map((ruta) => ruta.toString())
                  .toList() ??
              <String>[];
          final guardado = await _api.crearReporteDatos(datosServidor);
          // Una sola transacción SQLite: registra fotos y quita el pendiente.
          await _local.confirmarReporteConFotos(
            idUsuario: idUsuario,
            idLocal: r.id,
            idReporte: guardado.idReporte,
            fotos: fotos,
          );
          reportes.removeWhere((e) => e.idReporte == guardado.idReporte);
          reportes.insert(0, guardado);
          await _local.guardarReportes(
            idUsuario,
            reportes.map((e) => e.toCacheJson()).toList(),
          );
          _agregarNotificacion(
            'Reporte recibido',
            'Folio REP-${guardado.idReporte}: ${guardado.tipo}.',
          );
          servidorDisponible = true;
          try {
            await ServicioNotificaciones.instancia.mostrar(
              id: guardado.idReporte,
              titulo: 'Reporte recibido',
              mensaje: 'REP-${guardado.idReporte} · ${guardado.tipo}',
            );
          } catch (_) {
            /* Los permisos de notificación son opcionales. */
          }
        } on ExcepcionApi catch (e) {
          if (e.codigo == null || e.codigo! >= 500) {
            servidorDisponible = false;
            break;
          }
          servidorDisponible = true;
          if (e.codigo == 401 || e.codigo == 403) {
            // Nunca expulsar al cliente por un token expirado.
            // Se conserva la sesión y los reportes locales.
            requiereReautenticacion = true;
            _agregarNotificacion(
              'Renueva tu acceso',
              'Para enviar reportes debes autenticarte otra vez. '
                  'Tu información local sigue disponible.',
            );
            break;
          }
          if (e.codigo == 429) {
            // El servidor conserva el reporte sin aceptar; se reintentará
            // después, no crear uno nuevo para saltar el límite.
            break;
          }
          await _local.marcarParaRevision(r.id, idUsuario, e.mensaje);
          _agregarNotificacion('Revisar reporte guardado', e.mensaje);
        } catch (_) {
          servidorDisponible = false;
          break;
        }
      }
      colaReportes = await _local.cola(idUsuario);

      // ===== ENVÍO DE EVIDENCIAS YA ASOCIADAS A FOLIO =====
      // Si falla la subida, se conserva la copia local sin perder el folio.
      final fotosPendientes = await _local.evidencias(idUsuario);
      for (final evidencia in fotosPendientes) {
        if (!servidorDisponible) break;
        try {
          await _api.subirEvidencias(evidencia.idReporte, evidencia.rutas);
          await _local.quitarEvidencias(idUsuario, evidencia.idReporte);
          await const ServicioFotos().eliminar(evidencia.rutas);
          _agregarNotificacion(
            'Evidencias recibidas',
            'Fotografías del folio REP-${evidencia.idReporte} guardadas en SAP Ocosingo.',
          );
        } catch (_) {
          // El servidor puede no tener aún el endpoint publicado.
          // No borrar fotografías locales en ese caso.
          break;
        }
      }
      colaEvidencias = await _local.evidencias(idUsuario);
    } finally {
      _sincronizando = false;
      notifyListeners();
    }
  }

  Future<void> descartarCopiaLocal(String id) async {
    if (sesion == null || _sincronizando) return;
    final encontrados = colaReportes.where((e) => e.id == id).toList();
    await _local.quitarPendiente(id, sesion!.idUsuario);
    for (final reporte in encontrados) {
      final fotos =
          (reporte.datos['_fotos_locales'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          <String>[];
      await const ServicioFotos().eliminar(fotos);
    }
    colaReportes = await _local.cola(sesion!.idUsuario);
    notifyListeners();
  }

  Future<String?> cancelarReporte(int idReporte) async {
    _cambiarCarga(true);
    try {
      final actualizado = await _api.cancelarReporte(idReporte);
      final index = reportes.indexWhere((r) => r.idReporte == idReporte);
      if (index >= 0) reportes[index] = actualizado;
      _agregarNotificacion(
        'Reporte cancelado',
        'El folio REP-$idReporte se marcó como Cancelado.',
      );
      notifyListeners();
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  Future<List<HistorialReporte>> historialReporte(int idReporte) async {
    try {
      return await _api.obtenerHistorial(idReporte);
    } catch (_) {
      return [];
    }
  }

  Future<String?> enviarComentario({
    required String asunto,
    required String mensaje,
  }) async {
    _cambiarCarga(true);
    try {
      final creado = await _api.crearComentario(
        asunto: asunto.trim(),
        mensaje: mensaje.trim(),
      );
      comentarios.insert(0, creado);
      _agregarNotificacion(
        'Mensaje enviado',
        'Tu comentario fue enviado al administrador de SAP Ocosingo.',
      );
      notifyListeners();
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  Future<String?> cambiarContrasena(String actual, String nueva) async {
    _cambiarCarga(true);
    try {
      await _api.cambiarContrasena(actual, nueva);
      _agregarNotificacion(
        'Contraseña actualizada',
        'Tu contraseña se modificó correctamente.',
      );
      return null;
    } catch (e) {
      return _mensajeError(e);
    } finally {
      _cambiarCarga(false);
    }
  }

  // ===== AYUDA DE CUENTA SIN CAMBIAR EL SERVIDOR =====
  Future<String?> reenviarVerificacion(String correo) async {
    try {
      return await _api.reenviarVerificacion(correo);
    } catch (e) {
      return _mensajeError(e);
    }
  }

  Future<String> solicitarRecuperacion(String identificador) async {
    return _api.solicitarRecuperacion(identificador);
  }

  Future<String> restablecerContrasena({
    required String identificador,
    required String codigo,
    required String contrasena,
  }) async {
    return _api.restablecerContrasena(
      identificador: identificador,
      codigo: codigo,
      contrasena: contrasena,
    );
  }

  Future<void> sincronizarConAdministrador() async {
    await comprobarConexion();
  }

  // ==========================================================
  // ACCESIBILIDAD: CAMBIOS INMEDIATOS EN TODAS LAS PANTALLAS
  // El valor se guarda en el teléfono, no en MariaDB.
  // ==========================================================
  Future<void> establecerEscalaTexto(double nuevaEscala) async {
    final ajustada = EscalaTexto.ajustar(nuevaEscala);
    if (ajustada == escalaTexto) return;
    escalaTexto = ajustada;
    notifyListeners();
    await _almacenamiento.guardarEscalaTexto(ajustada);
  }

  Future<void> aumentarLetra() =>
      establecerEscalaTexto(EscalaTexto.aumentar(escalaTexto));

  Future<void> disminuirLetra() =>
      establecerEscalaTexto(EscalaTexto.disminuir(escalaTexto));

  Future<void> restablecerLetra() => establecerEscalaTexto(EscalaTexto.normal);

  Future<void> cambiarTema() async {
    temaOscuro = !temaOscuro;
    await _almacenamiento.guardarTemaOscuro(temaOscuro);
    notifyListeners();
  }

  void marcarNotificacionLeida(int id) {
    final index = _notificaciones.indexWhere((n) => n.id == id);
    if (index >= 0) {
      _notificaciones[index] = _notificaciones[index].marcarLeida();
      notifyListeners();
    }
  }

  void marcarTodasLeidas() {
    for (var i = 0; i < _notificaciones.length; i++) {
      _notificaciones[i] = _notificaciones[i].marcarLeida();
    }
    notifyListeners();
  }

  Future<void> _cargarDatos({required bool notificarCambios}) async {
    final estadosAnteriores = {for (final r in reportes) r.idReporte: r.estado};
    final resultados = await Future.wait<dynamic>([
      _api.obtenerPerfil(),
      _api.listarReportes(),
      _api.listarComentarios(),
    ]);
    cliente = resultados[0] as Cliente;
    if (sesion != null) {
      await _local.guardarPerfil(sesion!.idUsuario, cliente!);
    }
    final nuevosReportes = resultados[1] as List<Reporte>;
    comentarios = resultados[2] as List<Comentario>;

    if (notificarCambios) {
      for (final reporte in nuevosReportes) {
        final anterior = estadosAnteriores[reporte.idReporte];
        if (anterior != null && anterior != reporte.estado) {
          final mensaje =
              'REP-${reporte.idReporte} cambió de $anterior a ${reporte.estado}.';
          _agregarNotificacion('Estado de reporte actualizado', mensaje);
          await ServicioNotificaciones.instancia.mostrar(
            id: 100000 + reporte.idReporte,
            titulo: 'Actualización de reporte',
            mensaje: mensaje,
          );
        }
      }
    }
    reportes = nuevosReportes;
    if (sesion != null) {
      await _local.guardarReportes(
        sesion!.idUsuario,
        nuevosReportes.map((r) => r.toCacheJson()).toList(),
      );
      await _actualizarAvisos();
    }
    servidorDisponible = true;
    notifyListeners();
  }

  // ==========================================================
  // NOTIFICACIONES DE AVISOS EN PRIMER PLANO
  // - Primer acceso: conserva los avisos antiguos sin saturar el móvil.
  // - Siguientes consultas: avisa únicamente sobre IDs nuevos.
  // - Offline: conserva la caché de avisos de SQLite.
  // ==========================================================
  Future<void> _actualizarAvisos() async {
    if (_consultandoAvisos || sesion == null) return;
    _consultandoAvisos = true;
    final idUsuario = sesion!.idUsuario;
    try {
      final datos = await _api.listarAvisos();
      final actualizados = datos.map(AvisoLocal.desdeJson).toList();
      final notificados = await _almacenamiento.leerAvisosNotificados(
        idUsuario,
      );
      final idsActuales = actualizados.map((aviso) => aviso.id).toSet();

      if (notificados == null) {
        // La primera consulta fija una base sin reenviar avisos antiguos.
        await _almacenamiento.guardarAvisosNotificados(idUsuario, idsActuales);
      } else {
        final nuevos = actualizados
            .where((aviso) => !notificados.contains(aviso.id))
            .toList();

        // Avisos nuevos: mostrar alerta del sistema y centro de avisos.
        // El permiso de notificaciones puede haber sido denegado en Android.
        for (final aviso in nuevos.take(5)) {
          _agregarNotificacion('SAP Ocosingo: ${aviso.titulo}', aviso.mensaje);
          try {
            await ServicioNotificaciones.instancia.mostrar(
              id: 200000 + aviso.id,
              titulo: 'SAP Ocosingo: ${aviso.titulo}',
              mensaje: aviso.mensaje,
              esAviso: true,
            );
          } catch (_) {
            // La lectura del aviso funciona aun sin permiso de alertas.
          }
        }
        await _almacenamiento.guardarAvisosNotificados(idUsuario, {
          ...notificados,
          ...idsActuales,
        });
      }

      // Si se oculta un aviso, desaparece al actualizar con conexión.
      avisos = actualizados;
      await _local.guardarAvisos(idUsuario, actualizados);
      notifyListeners();
    } catch (_) {
      // Conserva los avisos disponibles en SQLite.
    } finally {
      _consultandoAvisos = false;
    }
  }

  int _conteoEstado(String estado) => reportes
      .where((r) => r.estado.toLowerCase() == estado.toLowerCase())
      .length;

  void _agregarNotificacion(String titulo, String mensaje) {
    final id = DateTime.now().microsecondsSinceEpoch.remainder(2147483647);
    _notificaciones.add(
      NotificacionApp(
        id: id,
        titulo: titulo,
        mensaje: mensaje,
        fecha: DateTime.now(),
      ),
    );
  }

  void _cambiarCarga(bool value) {
    cargando = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _red?.cancel();
    _sondeoConexion?.cancel();
    _sondeoAvisos?.cancel();
    super.dispose();
  }

  String _mensajeError(Object error) {
    ultimoError = error.toString();
    return ultimoError!;
  }
}
