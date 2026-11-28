import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../tema/colores_app.dart';
import '../../widgets/widgets_sap.dart';
import 'activar_cuenta.dart';
import 'recuperar_contrasena.dart';
import '../principal/ajustes_accesibilidad.dart';

class IniciarSesion extends StatefulWidget {
  const IniciarSesion({super.key, required this.controlador});
  final ControladorApp controlador;

  @override
  State<IniciarSesion> createState() => _IniciarSesionState();
}

class _IniciarSesionState extends State<IniciarSesion> {
  final _form = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _contrasena = TextEditingController();
  bool _ocultar = true;

  @override
  void dispose() {
    _usuario.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_form.currentState!.validate()) return;
    final error = await widget.controlador.iniciarSesion(
      _usuario.text,
      _contrasena.text,
    );
    if (!mounted || error == null) return;
    mostrarMensaje(context, error, error: true);
  }

  // ===== REENVÍO DEL ENLACE DE VERIFICACIÓN =====
  Future<void> _reenviarEnlace() async {
    final correo = TextEditingController();
    final elegido = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reenviar verificación'),
        content: TextField(
          controller: correo,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Correo registrado',
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, correo.text.trim()),
            child: const Text('Reenviar'),
          ),
        ],
      ),
    );
    correo.dispose();
    if (!mounted || elegido == null || elegido.isEmpty) return;

    final respuesta = await widget.controlador.reenviarVerificacion(elegido);
    if (!mounted) return;
    mostrarMensaje(
      context,
      respuesta ?? 'Revisa tu correo electrónico.',
      error:
          respuesta != null &&
          (respuesta.toLowerCase().contains('error') ||
              respuesta.toLowerCase().contains('intentos')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/fondo.png', fit: BoxFit.cover),
          Container(color: ColoresApp.fondoOscuro.withValues(alpha: .78)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                      child: Form(
                        key: _form,
                        child: Column(
                          children: [
                            const LogoSap(altura: 95),
                            const SizedBox(height: 10),
                            Text(
                              'SAP Ocosingo',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Acceso exclusivo para clientes',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 24),
                            TextFormField(
                              controller: _usuario,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Correo electrónico o usuario',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? 'Escribe tu correo o usuario.'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _contrasena,
                              obscureText: _ocultar,
                              onFieldSubmitted: (_) => _entrar(),
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _ocultar = !_ocultar),
                                  icon: Icon(
                                    _ocultar
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) => (v ?? '').isEmpty
                                  ? 'Escribe tu contraseña.'
                                  : null,
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: widget.controlador.cargando
                                    ? null
                                    : _entrar,
                                icon: widget.controlador.cargando
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.login_rounded),
                                label: const Text('Iniciar sesión'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // ===== REGISTRO Y RECUPERACIÓN =====
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 12,
                              runSpacing: 6,
                              children: [
                                TextButton.icon(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ActivarCuenta(
                                        controlador: widget.controlador,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.person_add_alt_rounded,
                                  ),
                                  label: const Text('Activar cuenta'),
                                ),
                                TextButton.icon(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RecuperarContrasena(
                                        controlador: widget.controlador,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(Icons.lock_reset_rounded),
                                  label: const Text('Olvidé mi contraseña'),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: _reenviarEnlace,
                              child: const Text(
                                '¿No recibiste el enlace de verificación?',
                              ),
                            ),
                            // ===== ACCESIBILIDAD ANTES DE INICIAR SESIÓN =====
                            TextButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AjustesAccesibilidad(
                                    controlador: widget.controlador,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.text_fields_rounded),
                              label: const Text('Ajustar tamaño de letra'),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Servidor oficial: ${widget.controlador.servidor}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: ColoresApp.textoAtenuadoClaro,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
