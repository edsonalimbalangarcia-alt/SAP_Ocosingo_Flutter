import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../tema/colores_app.dart';
import '../../widgets/widgets_sap.dart';
import '../informacion/ayuda.dart';
import '../informacion/informacion.dart';
import '../principal/ajustes_accesibilidad.dart';
import 'editar_cliente.dart';

class PerfilCliente extends StatelessWidget {
  const PerfilCliente({super.key, required this.controlador});
  final ControladorApp controlador;

  @override
  Widget build(BuildContext context) {
    final c = controlador.cliente;
    if (c == null) {
      // No bloquear indefinidamente el perfil cuando no hay red ni caché.
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: EstadoVacio(
            icono: Icons.person_off_outlined,
            titulo: 'Perfil no disponible sin conexión',
            mensaje: 'Conéctate una vez para descargar los datos de tu perfil.',
            accion: FilledButton.icon(
              onPressed: controlador.refrescarTodo,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
      children: [
        const EncabezadoSeccion(
          'Mi perfil',
          subtitulo: 'Datos vinculados a tu cuenta de cliente de SAP Ocosingo.',
          icono: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: ColoresApp.azulMedio.withValues(alpha: .14),
                  child: Text(
                    c.nombre.isEmpty ? 'C' : c.nombre.trim()[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: ColoresApp.azulMedio,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  c.nombre,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cliente #${c.idCliente} · ${controlador.sesion?.usuario ?? ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 18),
                _Dato(
                  icono: Icons.phone_outlined,
                  titulo: 'Teléfono',
                  texto: c.telefono,
                ),
                _Dato(
                  icono: Icons.home_outlined,
                  titulo: 'Domicilio principal',
                  texto: c.domicilioPrincipal,
                ),
                if (c.domicilioAlterno != null)
                  _Dato(
                    icono: Icons.location_city_outlined,
                    titulo: 'Domicilio alterno',
                    texto: c.domicilioAlterno!,
                  ),
                _Dato(
                  icono: Icons.cake_outlined,
                  titulo: 'Fecha de nacimiento',
                  texto: formatoFecha(c.fechaNacimiento),
                ),
                _Dato(
                  icono: Icons.badge_outlined,
                  titulo: 'Sexo',
                  texto: c.sexo,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditarCliente(controlador: controlador),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar contacto'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.lock_outline_rounded,
                  color: ColoresApp.azulMedio,
                ),
                title: const Text('Cambiar contraseña'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _cambiarContrasena(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  controlador.temaOscuro
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  color: ColoresApp.azulMedio,
                ),
                title: Text(
                  controlador.temaOscuro
                      ? 'Usar modo claro'
                      : 'Usar modo oscuro',
                ),
                trailing: Switch(
                  value: controlador.temaOscuro,
                  onChanged: (_) => controlador.cambiarTema(),
                ),
                onTap: controlador.cambiarTema,
              ),
              const Divider(height: 1),
              // ===== ACCESIBILIDAD DEL PERFIL =====
              ListTile(
                leading: const Icon(
                  Icons.text_fields_rounded,
                  color: ColoresApp.azulMedio,
                ),
                title: const Text('Tamaño de letra'),
                subtitle: Text('${(controlador.escalaTexto * 100).round()} %'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AjustesAccesibilidad(controlador: controlador),
                  ),
                ),
              ),
              const Divider(height: 1),
              // ===== SERVIDOR FIJO: SOLO ESTADO DE CONEXIÓN =====
              ListTile(
                leading: Icon(
                  controlador.servidorDisponible
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                  color: ColoresApp.azulMedio,
                ),
                title: const Text('Conexión con SAP Ocosingo'),
                subtitle: Text(
                  controlador.servidorDisponible
                      ? 'Conectado al servidor oficial'
                      : 'Sin conexión. Los reportes se pueden guardar localmente.',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.help_outline_rounded,
                  color: ColoresApp.azulMedio,
                ),
                title: const Text('Centro de ayuda'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Ayuda()),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.info_outline_rounded,
                  color: ColoresApp.azulMedio,
                ),
                title: const Text('Acerca de SAP Ocosingo'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Informacion()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: ColoresApp.peligro,
            side: const BorderSide(color: ColoresApp.peligro),
          ),
          onPressed: () async {
            final ok = await confirmarAccion(
              context,
              titulo: 'Cerrar sesión',
              mensaje: 'Tendrás que volver a escribir tus credenciales para acceder a la aplicación.',
              confirmar: 'Cerrar sesión',
              peligro: true,
            );
            if (ok) await controlador.cerrarSesion();
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Cerrar sesión'),
        ),
      ],
    );
  }

  Future<void> _cambiarContrasena(BuildContext context) async {
    final actual = TextEditingController();
    final nueva = TextEditingController();
    final confirmar = TextEditingController();
    final form = GlobalKey<FormState>();

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar contraseña'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: actual,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña actual',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: nueva,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nueva contraseña',
                ),
                validator: (v) =>
                    (v ?? '').length < 8 ? 'Mínimo 8 caracteres.' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: confirmar,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirmar nueva contraseña',
                ),
                validator: (v) =>
                    v != nueva.text ? 'Las contraseñas no coinciden.' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );

    if (guardar == true && context.mounted) {
      final error = await controlador.cambiarContrasena(
        actual.text,
        nueva.text,
      );
      if (context.mounted)
        mostrarMensaje(
          context,
          error ?? 'Contraseña actualizada.',
          error: error != null,
        );
    }
    actual.dispose();
    nueva.dispose();
    confirmar.dispose();
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.titulo, required this.texto});
  final IconData icono;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: ColoresApp.azulMedio),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(texto),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
