import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../widgets/widgets_sap.dart';
import '../clientes/perfil_cliente.dart';
import '../comentarios/inicio_comentario.dart';
import '../informacion/ayuda.dart';
import '../informacion/informacion.dart';
import '../inicio/inicio_cliente.dart';
import '../reportes/crear_reporte.dart';
import '../reportes/inicio_reporte.dart';
import 'ajustes_accesibilidad.dart';
import 'centro_avisos.dart';
import 'estado_sincronizacion.dart';
import 'notificaciones.dart';

// ===== NAVEGACIÓN PRINCIPAL CON MENÚ HAMBURGUESA =====
// Conserva las cinco pantallas del proyecto original y retira la barra inferior.
class NavegacionCliente extends StatefulWidget {
  const NavegacionCliente({super.key, required this.controlador});

  final ControladorApp controlador;

  @override
  State<NavegacionCliente> createState() => _NavegacionClienteState();
}

class _NavegacionClienteState extends State<NavegacionCliente>
    with WidgetsBindingObserver {
  int _indice = 0;
  late int _ultimoAvisoAtendido;

  static const _titulos = <String>[
    'Inicio',
    'Mis reportes',
    'Crear reporte',
    'Mensajes',
    'Mi perfil',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ultimoAvisoAtendido = widget.controlador.secuenciaAvisoConexion;
    widget.controlador.addListener(_mostrarCambioConexion);
  }

  @override
  void dispose() {
    widget.controlador.removeListener(_mostrarCambioConexion);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ===== MENSAJES AUTOMÁTICOS AL PERDER/RECUPERAR INTERNET =====
  void _mostrarCambioConexion() {
    final c = widget.controlador;
    if (_ultimoAvisoAtendido == c.secuenciaAvisoConexion) return;
    _ultimoAvisoAtendido = c.secuenciaAvisoConexion;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final texto = c.ultimoAvisoConexion;
      if (texto == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(texto),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'ENTENDIDO', onPressed: () {}),
          ),
        );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controlador.sincronizarConAdministrador();
    }
  }

  void _seleccionar(int indice) {
    Navigator.pop(context);
    setState(() => _indice = indice);
  }

  void _abrir(Widget pantalla) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
  }

  // ===== RENOVACIÓN MANUAL SOLO SI EL SERVIDOR INVALIDÓ LA SESIÓN =====
  Future<void> _renovarAcceso() async {
    final usuario = TextEditingController(
      text: widget.controlador.sesion?.usuario ?? '',
    );
    final contrasena = TextEditingController();
    final datos = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Renovar acceso'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Tu sesión local permanece abierta. Para sincronizar, confirma tu correo o usuario y contraseña.',
            ),
            TextField(
              controller: usuario,
              decoration: const InputDecoration(labelText: 'Correo o usuario'),
            ),
            TextField(
              controller: contrasena,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, {
              'usuario': usuario.text.trim(),
              'contrasena': contrasena.text,
            }),
            child: const Text('Renovar'),
          ),
        ],
      ),
    );
    usuario.dispose();
    contrasena.dispose();
    if (!mounted || datos == null) return;
    final error = await widget.controlador.iniciarSesion(
      datos['usuario'] ?? '',
      datos['contrasena'] ?? '',
    );
    if (mounted) {
      mostrarMensaje(
        context,
        error ?? 'Acceso renovado. Sincronizando datos.',
        error: error != null,
      );
    }
  }

  Future<void> _actualizar() async {
    Navigator.pop(context);
    final error = await widget.controlador.refrescarTodo();
    if (mounted) {
      mostrarMensaje(
        context,
        error ?? 'Información actualizada.',
        error: error != null,
      );
    }
  }

  // ===== MENÚ DESLIZABLE Y ACCIONES DE CUENTA =====
  Widget _opcion({
    required IconData icono,
    required String titulo,
    required VoidCallback alTocar,
    bool seleccionado = false,
    String? detalle,
  }) {
    return ListTile(
      leading: Icon(icono),
      title: Text(titulo),
      subtitle: detalle == null ? null : Text(detalle),
      selected: seleccionado,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: alTocar,
    );
  }

  Widget _menu(BuildContext context) {
    final c = widget.controlador;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const LogoSap(altura: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SAP Ocosingo',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(c.sesion?.usuario ?? 'Portal de clientes'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Card(
              child: ListTile(
                dense: true,
                leading: Icon(
                  c.servidorDisponible
                      ? Icons.wifi_rounded
                      : Icons.wifi_off_rounded,
                ),
                title: Text(
                  c.servidorDisponible ? 'Conectado' : 'Modo sin conexión',
                ),
                subtitle: Text(
                  c.cantidadEnCola == 0
                      ? 'Sin reportes pendientes de envío'
                      : '${c.cantidadEnCola} reporte(s) por enviar',
                ),
              ),
            ),
            const Divider(),
            _opcion(
              icono: Icons.home_outlined,
              titulo: 'Inicio',
              seleccionado: _indice == 0,
              alTocar: () => _seleccionar(0),
            ),
            _opcion(
              icono: Icons.receipt_long_outlined,
              titulo: 'Mis reportes',
              seleccionado: _indice == 1,
              alTocar: () => _seleccionar(1),
            ),
            _opcion(
              icono: Icons.add_location_alt_outlined,
              titulo: 'Crear reporte',
              seleccionado: _indice == 2,
              alTocar: () => _seleccionar(2),
            ),
            _opcion(
              icono: Icons.chat_bubble_outline_rounded,
              titulo: 'Mensajes',
              seleccionado: _indice == 3,
              alTocar: () => _seleccionar(3),
            ),
            _opcion(
              icono: Icons.person_outline_rounded,
              titulo: 'Mi perfil',
              seleccionado: _indice == 4,
              alTocar: () => _seleccionar(4),
            ),
            const Divider(),
            _opcion(
              icono: Icons.campaign_outlined,
              titulo: 'Avisos y cuidado del agua',
              alTocar: () => _abrir(CentroAvisos(controlador: c)),
            ),
            _opcion(
              icono: Icons.notifications_none_rounded,
              titulo: 'Notificaciones',
              alTocar: () => _abrir(VistaNotificaciones(controlador: c)),
            ),
            _opcion(
              icono: Icons.sync_rounded,
              titulo: 'Estado de sincronización',
              alTocar: () => _abrir(EstadoSincronizacion(controlador: c)),
            ),
            _opcion(
              icono: Icons.refresh_rounded,
              titulo: 'Actualizar información',
              alTocar: _actualizar,
            ),
            const Divider(),
            SwitchListTile.adaptive(
              secondary: Icon(
                c.temaOscuro
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
              ),
              title: const Text('Modo oscuro'),
              value: c.temaOscuro,
              onChanged: (_) => c.cambiarTema(),
            ),
            // ===== ACCESIBILIDAD DEL CLIENTE =====
            _opcion(
              icono: Icons.text_fields_rounded,
              titulo: 'Tamaño de letra',
              detalle: '${(c.escalaTexto * 100).round()} %',
              alTocar: () => _abrir(AjustesAccesibilidad(controlador: c)),
            ),
            _opcion(
              icono: Icons.help_outline_rounded,
              titulo: 'Ayuda',
              alTocar: () => _abrir(const Ayuda()),
            ),
            _opcion(
              icono: Icons.info_outline_rounded,
              titulo: 'Acerca de',
              alTocar: () => _abrir(const Informacion()),
            ),
            const Divider(),
            _opcion(
              icono: Icons.logout_rounded,
              titulo: 'Cerrar sesión',
              alTocar: () async {
                Navigator.pop(context);
                await c.cerrarSesion();
              },
            ),
          ],
        ),
      ),
    );
  }

  // ===== PANTALLA PRINCIPAL SIN BARRA DE NAVEGACIÓN INFERIOR =====
  @override
  Widget build(BuildContext context) {
    final c = widget.controlador;
    final paginas = <Widget>[
      InicioCliente(controlador: c, irA: (i) => setState(() => _indice = i)),
      InicioReporte(controlador: c),
      CrearReporte(
        controlador: c,
        alGuardar: () => setState(() => _indice = 1),
      ),
      InicioComentario(controlador: c),
      PerfilCliente(controlador: c),
    ];

    return Scaffold(
      // Scaffold añade automáticamente el botón hamburguesa arriba a la izquierda.
      drawer: _menu(context),
      appBar: AppBar(
        title: Text(_titulos[_indice]),
        actions: [
          if (c.cantidadEnCola > 0)
            IconButton(
              tooltip: 'Ver reportes pendientes',
              icon: Badge(
                label: Text('${c.cantidadEnCola}'),
                child: const Icon(Icons.cloud_upload_outlined),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EstadoSincronizacion(controlador: c),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          if (!c.servidorDisponible)
            MaterialBanner(
              leading: const Icon(Icons.wifi_off_rounded),
              content: const Text(
                'Sin conexión. Puedes consultar tus datos guardados y '
                'registrar reportes para enviarlos después.',
              ),
              actions: [
                TextButton(
                  onPressed: () => c.comprobarConexion(),
                  child: const Text('REINTENTAR'),
                ),
              ],
            ),
          if (c.requiereReautenticacion)
            MaterialBanner(
              leading: const Icon(Icons.lock_clock_rounded),
              content: const Text(
                'La sesión del servidor venció o fue revocada. '
                'Tus reportes locales siguen disponibles.',
              ),
              actions: [
                TextButton(
                  onPressed: _renovarAcceso,
                  child: const Text('RENOVAR ACCESO'),
                ),
              ],
            ),
          Expanded(
            child: Stack(
              children: [
                IndexedStack(index: _indice, children: paginas),
                if (c.cargando || c.sincronizando)
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
