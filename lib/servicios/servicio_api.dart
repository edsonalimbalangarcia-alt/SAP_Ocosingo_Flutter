import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../configuracion/configuracion_app.dart';
import '../modelos/cliente.dart';
import '../modelos/comentario.dart';
import '../modelos/historial_reporte.dart';
import '../modelos/reporte.dart';
import '../modelos/sesion_usuario.dart';

class ExcepcionApi implements Exception {
  const ExcepcionApi(this.mensaje, {this.codigo});
  final String mensaje;
  final int? codigo;
  @override
  String toString() => mensaje;
}

class ResultadoSesion {
  const ResultadoSesion({
    required this.sesion,
    required this.token,
    required this.refreshToken,
  });
  final SesionUsuario sesion;
  final String token;
  final String refreshToken;
}

// ===== CONEXIÓN ÚNICA CON LA API OFICIAL =====
// La app no permite editar la dirección del servidor desde la interfaz.
class ServicioApi {
  ServicioApi();

  String? token;
  String? refreshToken;
  Future<void> Function(String token, String refreshToken)?
  onCredencialesRenovadas;
  Future<bool>? _renovacionActual;

  String get baseUrl => ConfiguracionApp.apiPredeterminada;

  Map<String, String> get _cabeceras => {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
    if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> _solicitud(
    String ruta, {
    String metodo = 'GET',
    Map<String, dynamic>? cuerpo,
    bool permitirRenovacion = true,
  }) async {
    final uri = Uri.parse('$baseUrl/$ruta');
    final encoded = cuerpo == null ? null : jsonEncode(cuerpo);
    late http.Response response;
    try {
      switch (metodo) {
        case 'POST':
          response = await http
              .post(uri, headers: _cabeceras, body: encoded)
              .timeout(ConfiguracionApp.tiempoEspera);
          break;
        case 'PUT':
          response = await http
              .put(uri, headers: _cabeceras, body: encoded)
              .timeout(ConfiguracionApp.tiempoEspera);
          break;
        case 'DELETE':
          response = await http
              .delete(uri, headers: _cabeceras, body: encoded)
              .timeout(ConfiguracionApp.tiempoEspera);
          break;
        default:
          response = await http
              .get(uri, headers: _cabeceras)
              .timeout(ConfiguracionApp.tiempoEspera);
      }
    } catch (_) {
      throw ExcepcionApi(
        'No fue posible contactar al servidor. Los reportes pueden guardarse sin internet y enviarse después.',
      );
    }

    // ===== RENOVACIÓN AUTOMÁTICA DEL TOKEN DE 24 HORAS =====
    // Solo se reintenta una vez y nunca se elimina la sesión local.
    if (response.statusCode == 401 &&
        permitirRenovacion &&
        ruta != 'autenticacion/renovar_sesion.php' &&
        ruta != 'autenticacion/iniciar_sesion.php' &&
        refreshToken != null &&
        refreshToken!.isNotEmpty) {
      if (await renovarSesion()) {
        return _solicitud(
          ruta,
          metodo: metodo,
          cuerpo: cuerpo,
          permitirRenovacion: false,
        );
      }
    }

    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      data = decoded;
    } catch (_) {
      final tipo = response.headers['content-type'] ?? '';
      final detalle = response.statusCode == 404
          ? 'La ruta no existe en el hosting. Comprueba que /api esté publicada en alwaysdata.'
          : tipo.contains('text/html')
          ? 'El servidor devolvió una página HTML en lugar de JSON. Revisa la URL de la API y los errores de PHP.'
          : 'El servidor respondió con un formato no válido.';
      throw ExcepcionApi(detalle, codigo: response.statusCode);
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw ExcepcionApi(
        data['message']?.toString() ?? 'No fue posible completar la operación.',
        codigo: response.statusCode,
      );
    }
    return data;
  }

  // ===== TOKEN PERSISTENTE CON ROTACIÓN EN ALWAYSdata =====
  Future<bool> renovarSesion() {
    return _renovacionActual ??= _renovarSesionInterna().whenComplete(() {
      _renovacionActual = null;
    });
  }

  Future<bool> _renovarSesionInterna() async {
    final guardado = refreshToken;
    if (guardado == null || guardado.isEmpty) return false;
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/autenticacion/renovar_sesion.php'),
            headers: const {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({'refresh_token': guardado}),
          )
          .timeout(ConfiguracionApp.tiempoEspera);
      if (response.statusCode != 200) return false;
      final data = jsonDecode(response.body);
      if (data is! Map || data['success'] != true) return false;
      final nuevoToken = data['token']?.toString() ?? '';
      final nuevoRefresh = data['refresh_token']?.toString() ?? '';
      if (nuevoToken.isEmpty || nuevoRefresh.isEmpty) return false;
      token = nuevoToken;
      refreshToken = nuevoRefresh;
      await onCredencialesRenovadas?.call(nuevoToken, nuevoRefresh);
      return true;
    } catch (_) {
      // Puede ser un problema temporal de red; no borrar datos del teléfono.
      return false;
    }
  }

  // ===== DIAGNÓSTICO DE API =====
  Future<String> probarConexion() async {
    final datos = await _solicitud('estado.php');
    return datos['message']?.toString() ?? 'Servidor disponible.';
  }

  // ===== RECUPERACIÓN Y VERIFICACIÓN DE CUENTAS =====
  Future<String> reenviarVerificacion(String correo) async {
    final datos = await _solicitud(
      'autenticacion/reenviar_verificacion.php',
      metodo: 'POST',
      cuerpo: {'correo': correo.trim()},
    );
    return datos['message']?.toString() ?? 'Revisa tu correo electrónico.';
  }

  Future<String> solicitarRecuperacion(String identificador) async {
    final valor = identificador.trim();
    final datos = await _solicitud(
      'autenticacion/solicitar_recuperacion.php',
      metodo: 'POST',
      cuerpo: {
        'identificador': valor,
        if (valor.contains('@')) 'correo': valor,
      },
    );
    return datos['message']?.toString() ?? 'Revisa tu correo electrónico.';
  }

  Future<String> restablecerContrasena({
    required String identificador,
    required String codigo,
    required String contrasena,
  }) async {
    final valor = identificador.trim();
    final datos = await _solicitud(
      'autenticacion/restablecer_contrasena.php',
      metodo: 'POST',
      cuerpo: {
        'identificador': valor,
        if (valor.contains('@')) 'correo': valor,
        'codigo': codigo.trim(),
        'password_nueva': contrasena,
      },
    );
    return datos['message']?.toString() ?? 'Contraseña actualizada.';
  }

  Future<ResultadoSesion> iniciarSesion(
    String usuario,
    String contrasena,
  ) async {
    final data = await _solicitud(
      'autenticacion/iniciar_sesion.php',
      metodo: 'POST',
      cuerpo: {
        'identificador': usuario.trim(),
        'username': usuario.trim(), // Compatible con la API anterior.
        'password': contrasena,
      },
    );
    final nuevoToken = data['token']?.toString() ?? '';
    if (nuevoToken.isEmpty)
      throw const ExcepcionApi('El servidor no devolvió un token de sesión.');
    token = nuevoToken;
    refreshToken = data['refresh_token']?.toString();
    return ResultadoSesion(
      sesion: SesionUsuario.fromJson(data['user'] as Map<String, dynamic>),
      token: nuevoToken,
      refreshToken: refreshToken ?? '',
    );
  }

  // ===== ACTIVACIÓN DE CLIENTE EN EL PADRÓN =====
  // El backend crea una cuenta pendiente de verificación y NO devuelve token.
  Future<String> activarCuenta({
    required int idCliente,
    required String telefono,
    required String fechaNacimiento,
    required String usuario,
    required String correo,
    required String contrasena,
  }) async {
    final datos = await _solicitud(
      'autenticacion/activar_cuenta.php',
      metodo: 'POST',
      cuerpo: {
        'id_cli': idCliente,
        'telefono': telefono.trim(),
        'fecha_nac': fechaNacimiento,
        'username': usuario.trim(),
        'correo': correo.trim().toLowerCase(),
        'password': contrasena,
      },
    );
    return datos['message']?.toString() ??
        'Cuenta creada. Revisa tu correo para verificarla.';
  }

  Future<SesionUsuario> sesionActual() async {
    final data = await _solicitud('autenticacion/sesion_actual.php');
    return SesionUsuario.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> cerrarSesion() async {
    try {
      await _solicitud(
        'autenticacion/cerrar_sesion.php',
        metodo: 'POST',
        cuerpo: {'refresh_token': refreshToken ?? ''},
      );
    } finally {
      token = null;
      refreshToken = null;
    }
  }

  Future<void> cambiarContrasena(String actual, String nueva) async {
    await _solicitud(
      'autenticacion/cambiar_contrasena.php',
      metodo: 'PUT',
      cuerpo: {'password_actual': actual, 'password_nueva': nueva},
    );
  }

  Future<Cliente> obtenerPerfil() async {
    final data = await _solicitud('clientes/perfil.php');
    return Cliente.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Cliente> actualizarPerfil(Cliente cliente) async {
    final data = await _solicitud(
      'clientes/perfil.php',
      metodo: 'PUT',
      cuerpo: {
        'dom_cli_1': cliente.domicilioPrincipal,
        'dom_cli_2': cliente.domicilioAlterno,
        'tel_cli': cliente.telefono,
        'latitud': cliente.latitud,
        'longitud': cliente.longitud,
      },
    );
    return Cliente.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<List<Reporte>> listarReportes() async {
    final data = await _solicitud('reportes/listar.php');
    return (data['data'] as List<dynamic>)
        .map((e) => Reporte.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Reporte> crearReporte(
    Reporte reporte, {
    required String clientRequestId,
  }) => crearReporteDatos({
    ...reporte.toJson(),
    'client_request_id': clientRequestId,
  });

  Future<Reporte> crearReporteDatos(Map<String, dynamic> datos) async {
    final data = await _solicitud(
      'reportes/crear.php',
      metodo: 'POST',
      cuerpo: datos,
    );
    return Reporte.fromJson(data['data'] as Map<String, dynamic>);
  }

  // ===== SUBIDA DE EVIDENCIAS CON TOKEN DEL CLIENTE =====
  Future<void> subirEvidencias(int idReporte, List<String> rutas) async {
    if (rutas.isEmpty || rutas.length > 4) {
      throw const ExcepcionApi('Selecciona entre 1 y 4 fotografías.');
    }

    final uri = Uri.parse('$baseUrl/reportes/subir_evidencias.php');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json'
      ..fields['id_rep'] = '$idReporte';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';

    try {
      for (final ruta in rutas) {
        if (!await File(ruta).exists()) {
          throw const ExcepcionApi(
            'Falta una fotografía guardada. Revisa las evidencias locales.',
          );
        }
        request.files.add(await http.MultipartFile.fromPath('fotos[]', ruta));
      }

      final stream = await request.send().timeout(const Duration(seconds: 45));
      final response = await http.Response.fromStream(stream);
      Map<String, dynamic> datos;
      try {
        datos = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        throw ExcepcionApi(
          'El servidor no devolvió JSON al recibir fotografías.',
          codigo: response.statusCode,
        );
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          datos['success'] != true) {
        throw ExcepcionApi(
          datos['message']?.toString() ??
              'No se pudieron guardar las fotografías.',
          codigo: response.statusCode,
        );
      }
    } on ExcepcionApi {
      rethrow;
    } catch (_) {
      throw const ExcepcionApi(
        'No hay conexión para subir las fotografías. Seguirán guardadas en el teléfono.',
      );
    }
  }

  Future<List<Map<String, dynamic>>> listarAvisos() async {
    final data = await _solicitud('avisos/listar.php');
    return (data['data'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<Reporte> cancelarReporte(int idReporte) async {
    final data = await _solicitud(
      'reportes/cancelar.php',
      metodo: 'PUT',
      cuerpo: {'id_rep': idReporte},
    );
    return Reporte.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<List<HistorialReporte>> obtenerHistorial(int idReporte) async {
    final data = await _solicitud('reportes/historial.php?id_rep=$idReporte');
    return (data['data'] as List<dynamic>)
        .map((e) => HistorialReporte.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Comentario>> listarComentarios() async {
    final data = await _solicitud('comentarios/listar.php');
    return (data['data'] as List<dynamic>)
        .map((e) => Comentario.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Comentario> crearComentario({
    required String asunto,
    required String mensaje,
  }) async {
    final data = await _solicitud(
      'comentarios/crear.php',
      metodo: 'POST',
      cuerpo: {'asunto': asunto, 'mensaje': mensaje},
    );
    return Comentario.fromJson(data['data'] as Map<String, dynamic>);
  }
}
