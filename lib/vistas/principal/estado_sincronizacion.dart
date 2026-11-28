import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../servicios/servicio_local.dart';
import '../../widgets/widgets_sap.dart';

// ===== SEGUIMIENTO DE REPORTES GUARDADOS EN SQLITE =====
class EstadoSincronizacion extends StatelessWidget {
  const EstadoSincronizacion({super.key, required this.controlador});

  final ControladorApp controlador;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controlador,
      builder: (context, _) {
        final cola = controlador.colaReportes;
        return Scaffold(
          appBar: AppBar(title: const Text('Estado de sincronización')),
          body: RefreshIndicator(
            onRefresh: () async {
              final error = await controlador.refrescarTodo();
              if (context.mounted && error != null) {
                mostrarMensaje(context, error, error: true);
              }
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: Icon(
                      controlador.servidorDisponible
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                    ),
                    title: Text(
                      controlador.servidorDisponible
                          ? 'Servidor disponible'
                          : 'Sin conexión con el servidor',
                    ),
                    subtitle: Text(
                      '${cola.length} reporte(s) pendientes · '
                      '${controlador.cantidadFotosPendientes} lote(s) de fotos pendientes',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: controlador.sincronizando
                      ? null
                      : () async {
                          final error = await controlador.refrescarTodo();
                          if (context.mounted) {
                            mostrarMensaje(
                              context,
                              error ?? 'Se comprobó el estado de tus reportes.',
                              error: error != null,
                            );
                          }
                        },
                  icon: const Icon(Icons.sync_rounded),
                  label: Text(
                    controlador.sincronizando
                        ? 'Sincronizando…'
                        : 'Comprobar conexión y sincronizar',
                  ),
                ),
                const SizedBox(height: 16),
                if (cola.isEmpty && controlador.cantidadFotosPendientes == 0)
                  const EstadoVacio(
                    icono: Icons.task_alt_outlined,
                    titulo: 'Sin reportes pendientes',
                    mensaje:
                        'Los reportes enviados se consultan en Mis reportes.',
                  )
                else
                  ...cola.map(
                    (ReporteEnCola reporte) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.pending_actions_rounded),
                        title: Text(
                          reporte.datos['tipo_rep']?.toString() ?? 'Reporte',
                        ),
                        subtitle: Text(
                          reporte.estado == 'requiere_revision'
                              ? 'Requiere revisión: ${reporte.error ?? 'Comprueba el estado con SAP Ocosingo.'}'
                              : 'Pendiente de envío. Aún no tiene folio oficial.',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  ),
                if (controlador.colaEvidencias.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Fotografías pendientes de subir',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  for (final evidencia in controlador.colaEvidencias)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.photo_library_outlined),
                        title: Text('Folio REP-${evidencia.idReporte}'),
                        subtitle: Text(
                          '${evidencia.rutas.length} foto(s) guardada(s) en el teléfono.',
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Los reportes de esta lista permanecen guardados en el teléfono. '
                  'El servidor asigna el folio solamente después de recibirlos.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
