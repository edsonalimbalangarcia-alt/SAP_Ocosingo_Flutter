import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../widgets/widgets_sap.dart';

class ActivarCuenta extends StatefulWidget {
  const ActivarCuenta({super.key, required this.controlador});
  final ControladorApp controlador;

  @override
  State<ActivarCuenta> createState() => _ActivarCuentaState();
}

class _ActivarCuentaState extends State<ActivarCuenta> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _telefono = TextEditingController();
  final _usuario = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  DateTime? _fecha;
  bool _ocultar = true;

  @override
  void dispose() {
    _id.dispose();
    _telefono.dispose();
    _usuario.dispose();
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final value = await showDatePicker(
      context: context,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
    );
    if (value != null) setState(() => _fecha = value);
  }

  Future<void> _activar() async {
    if (!_form.currentState!.validate() || _fecha == null) {
      if (_fecha == null)
        mostrarMensaje(
          context,
          'Selecciona tu fecha de nacimiento.',
          error: true,
        );
      return;
    }
    final error = await widget.controlador.activarCuenta(
      idCliente: int.parse(_id.text),
      telefono: _telefono.text,
      fechaNacimiento: _fecha!,
      usuario: _usuario.text,
      correo: _correo.text,
      contrasena: _contrasena.text,
    );
    if (!mounted) return;
    if (error == null) {
      // La verificación llega por correo; la sesión se abre después.
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Cuenta creada. Verifica el enlace de tu correo antes de iniciar sesión.',
          ),
        ),
      );
    } else {
      mostrarMensaje(context, error, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activar cuenta de cliente')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const EncabezadoSeccion(
            'Primera vez en la app',
            subtitulo: 'Tu registro debe existir previamente en el padrón de clientes del administrador.',
            icono: Icons.person_add_alt_1_rounded,
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _form,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _id,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Número de cliente',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (v) => int.tryParse(v ?? '') == null
                          ? 'Escribe un número de cliente válido.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _telefono,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Teléfono registrado',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (v) =>
                          (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
                          ? 'Escribe el teléfono registrado.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: _seleccionarFecha,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Fecha de nacimiento',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        child: Text(
                          _fecha == null
                              ? 'Seleccionar fecha'
                              : formatoFecha(_fecha!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _usuario,
                      decoration: const InputDecoration(
                        labelText: 'Nuevo usuario',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => (v ?? '').trim().length < 4
                          ? 'Usa al menos 4 caracteres.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    // ===== CORREO PARA ACTIVACIÓN POR ENLACE =====
                    TextFormField(
                      controller: _correo,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                      ),
                      validator: (value) {
                        final correo = (value ?? '').trim();
                        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            .hasMatch(correo)) {
                          return 'Escribe un correo válido.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _contrasena,
                      obscureText: _ocultar,
                      decoration: InputDecoration(
                        labelText: 'Nueva contraseña',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _ocultar = !_ocultar),
                          icon: Icon(
                            _ocultar
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) => (v ?? '').length < 8
                          ? 'Usa al menos 8 caracteres.'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.controlador.cargando
                            ? null
                            : _activar,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: const Text('Crear cuenta y verificar correo'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
