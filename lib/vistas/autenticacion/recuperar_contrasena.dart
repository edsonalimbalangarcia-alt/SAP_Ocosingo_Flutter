import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../widgets/widgets_sap.dart';

// ===== RECUPERACIÓN DE CONTRASEÑA PARA CLIENTES =====
// Mantiene el flujo ya disponible en la API PHP de SAP Ocosingo.
class RecuperarContrasena extends StatefulWidget {
  const RecuperarContrasena({super.key, required this.controlador});

  final ControladorApp controlador;

  @override
  State<RecuperarContrasena> createState() => _RecuperarContrasenaState();
}

class _RecuperarContrasenaState extends State<RecuperarContrasena> {
  final _identificador = TextEditingController();
  final _confirmacion = TextEditingController();
  final _codigo = TextEditingController();
  final _nueva = TextEditingController();
  bool _ocupado = false;
  bool _codigoSolicitado = false;
  bool _ocultar = true;

  @override
  void dispose() {
    _identificador.dispose();
    _confirmacion.dispose();
    _codigo.dispose();
    _nueva.dispose();
    super.dispose();
  }

  // ===== RECUPERACIÓN POR CORREO O TELÉFONO REGISTRADO =====
  bool get _identificadorValido {
    final valor = _identificador.text.trim();
    final correo = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(valor);
    final telefono =
        RegExp(r'^\+?[0-9\s\-]{10,18}$').hasMatch(valor) &&
        RegExp(r'\d').allMatches(valor).length >= 10;
    return correo || telefono;
  }

  Future<void> _solicitar() async {
    if (!_identificadorValido) {
      mostrarMensaje(
        context,
        'Introduce un correo válido o teléfono registrado.',
        error: true,
      );
      return;
    }

    setState(() => _ocupado = true);
    try {
      final mensaje = await widget.controlador.solicitarRecuperacion(
        _identificador.text.trim(),
      );
      if (!mounted) return;
      setState(() => _codigoSolicitado = true);
      mostrarMensaje(context, mensaje);
    } catch (error) {
      if (mounted) mostrarMensaje(context, '$error', error: true);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _restablecer() async {
    if (!_identificadorValido ||
        !RegExp(r'^\d{6}$').hasMatch(_codigo.text.trim())) {
      mostrarMensaje(
        context,
        'Escribe tu correo o teléfono y el código de 6 dígitos.',
        error: true,
      );
      return;
    }
    if (_nueva.text.length < 10) {
      mostrarMensaje(
        context,
        'La nueva contraseña necesita al menos 10 caracteres.',
        error: true,
      );
      return;
    }
    if (_nueva.text != _confirmacion.text) {
      mostrarMensaje(context, 'Las contraseñas no coinciden.', error: true);
      return;
    }

    setState(() => _ocupado = true);
    try {
      final mensaje = await widget.controlador.restablecerContrasena(
        identificador: _identificador.text.trim(),
        codigo: _codigo.text.trim(),
        contrasena: _nueva.text,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(mensaje)));
    } catch (error) {
      if (mounted) mostrarMensaje(context, '$error', error: true);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  // ===== INTERFAZ DE RECUPERACIÓN =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const EncabezadoSeccion(
            'Recuperar acceso',
            subtitulo: 'Usa tu correo o teléfono registrado. El código llegará al correo verificado de tu cuenta.',
            icono: Icons.lock_reset_rounded,
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  TextField(
                    controller: _identificador,
                    keyboardType: TextInputType.text,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.contact_mail_outlined),
                      labelText: 'Correo o teléfono registrado',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: _ocupado ? null : _solicitar,
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Enviar código de recuperación'),
                    ),
                  ),
                  if (_codigoSolicitado) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _codigo,
                      maxLength: 6,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.password_rounded),
                        labelText: 'Código de 6 dígitos',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nueva,
                      obscureText: _ocultar,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        labelText: 'Nueva contraseña',
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _ocultar = !_ocultar),
                          icon: Icon(
                            _ocultar ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _confirmacion,
                      obscureText: _ocultar,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.lock_reset_rounded),
                        labelText: 'Confirmar nueva contraseña',
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _ocupado ? null : _restablecer,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: const Text('Cambiar contraseña'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Por seguridad, solicita un código nuevo si el anterior venció. No compartas el código con otras personas.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
