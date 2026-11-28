import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../tema/colores_app.dart';
import '../../widgets/widgets_sap.dart';

class InicioComentario extends StatefulWidget {
  const InicioComentario({super.key, required this.controlador});
  final ControladorApp controlador;

  @override
  State<InicioComentario> createState() => _InicioComentarioState();
}

class _InicioComentarioState extends State<InicioComentario> {
  final _form = GlobalKey<FormState>();
  final _mensaje = TextEditingController();
  String _asunto = 'Sugerencia';

  @override
  void dispose() {
    _mensaje.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    final error = await widget.controlador.enviarComentario(
      asunto: _asunto,
      mensaje: _mensaje.text,
    );
    if (!mounted) return;
    if (error == null) {
      _mensaje.clear();
      mostrarMensaje(context, 'Mensaje enviado al administrador.');
    } else {
      mostrarMensaje(context, error, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        final error = await widget.controlador.refrescarTodo();
        if (mounted && error != null)
          mostrarMensaje(context, error, error: true);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
        children: [
          const EncabezadoSeccion(
            'Mensajes y sugerencias',
            subtitulo:
                'Comunícate directamente con el administrador de SAP Ocosingo.',
            icono: Icons.support_agent_rounded,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nuevo mensaje',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _asunto,
                      decoration: const InputDecoration(
                        labelText: 'Asunto',
                        prefixIcon: Icon(Icons.topic_outlined),
                      ),
                      items:
                          const [
                                'Sugerencia',
                                'Duda',
                                'Atención al cliente',
                                'Problema con la app',
                                'Otro',
                              ]
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                      onChanged: (value) =>
                          setState(() => _asunto = value ?? _asunto),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _mensaje,
                      maxLines: 5,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Mensaje',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                      ),
                      validator: (v) => (v ?? '').trim().length < 5
                          ? 'Escribe un mensaje más completo.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.controlador.cargando ? null : _enviar,
                        icon: const Icon(Icons.send_outlined),
                        label: const Text('Enviar al administrador'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const EncabezadoSeccion(
            'Mis mensajes',
            subtitulo: 'Historial de comentarios enviados desde tu cuenta.',
            icono: Icons.forum_outlined,
          ),
          const SizedBox(height: 12),
          if (widget.controlador.comentarios.isEmpty)
            const EstadoVacio(
              icono: Icons.chat_outlined,
              titulo: 'Sin mensajes',
              mensaje: 'Todavía no has enviado comentarios o sugerencias.',
            )
          else
            ...widget.controlador.comentarios.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.asunto ?? 'Mensaje',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: ColoresApp.azulMedio.withValues(
                                  alpha: .10,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                c.estado ?? 'Enviado',
                                style: const TextStyle(
                                  color: ColoresApp.azulMedio,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(c.mensaje),
                        const SizedBox(height: 8),
                        Text(
                          formatoFechaHora(c.fecha),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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
