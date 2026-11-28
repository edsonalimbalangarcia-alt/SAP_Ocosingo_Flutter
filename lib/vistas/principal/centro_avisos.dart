import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../widgets/widgets_sap.dart';

class CentroAvisos extends StatefulWidget {
  const CentroAvisos({super.key, required this.controlador});
  final ControladorApp controlador;
  @override
  State<CentroAvisos> createState() => _CentroAvisosState();
}

class _CentroAvisosState extends State<CentroAvisos> {
  int _pregunta = 0;
  bool? _respuesta;

  static const _preguntas =
      <({String pregunta, bool respuesta, String explicacion})>[
        (
          pregunta:
              '¿Cerrar la llave mientras te cepillas ayuda a ahorrar agua?',
          respuesta: true,
          explicacion: 'Sí: evita desperdiciar agua mientras no la utilizas.',
        ),
        (
          pregunta: '¿Una fuga pequeña se debe ignorar hasta que crezca?',
          respuesta: false,
          explicacion:
              'No: reportar una fuga a tiempo ayuda a evitar pérdidas mayores.',
        ),
        (
          pregunta: '¿Es útil revisar periódicamente si hay fugas en casa?',
          respuesta: true,
          explicacion:
              'Sí: detectar problemas temprano ayuda a cuidar el suministro.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final avisos = widget.controlador.avisos;
    final pregunta = _preguntas[_pregunta];
    return Scaffold(
      appBar: AppBar(title: const Text('Avisos y cuidado del agua')),
      body: RefreshIndicator(
        onRefresh: () async {
          final error = await widget.controlador.refrescarTodo();
          if (mounted && error != null)
            mostrarMensaje(
              context,
              'No se pudieron actualizar los avisos. Se conservan los guardados.',
            );
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      widget.controlador.servidorDisponible
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.controlador.servidorDisponible
                            ? 'Avisos consultados desde SAP Ocosingo. Puedes volver a verlos sin internet.'
                            : 'Mostrando avisos guardados. Pueden existir novedades que todavía no descargaste.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Avisos del servicio',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            if (avisos.isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.campaign_outlined),
                  title: Text('Sin avisos guardados'),
                  subtitle: Text(
                    'Conéctate y actualiza para recibir los avisos publicados por SAP Ocosingo.',
                  ),
                ),
              )
            else
              ...avisos.map(
                (a) => Card(
                  child: ExpansionTile(
                    leading: Icon(
                      a.tipo == 'Urgente'
                          ? Icons.warning_amber_rounded
                          : Icons.campaign_outlined,
                    ),
                    title: Text(a.titulo),
                    subtitle: Text(
                      '${a.tipo} · Publicado ${formatoFecha(a.fechaInicio)}',
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(a.mensaje),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 22),
            Text(
              'Mini reto: cuidemos el agua',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pregunta rápida',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pregunta.pregunta,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _respuesta = true),
                            child: const Text('Verdadero'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _respuesta = false),
                            child: const Text('Falso'),
                          ),
                        ),
                      ],
                    ),
                    if (_respuesta != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        '${_respuesta == pregunta.respuesta ? 'Correcto.' : 'Revisa tu respuesta.'} ${pregunta.explicacion}',
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: () => setState(() {
                            _pregunta = (_pregunta + 1) % _preguntas.length;
                            _respuesta = null;
                          }),
                          icon: const Icon(Icons.navigate_next),
                          label: const Text('Otra pregunta'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
