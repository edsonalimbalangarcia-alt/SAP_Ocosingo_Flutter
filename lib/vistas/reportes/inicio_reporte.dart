import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../modelos/reporte.dart';
import '../../widgets/widgets_sap.dart';
import 'detalle_reporte.dart';

class InicioReporte extends StatefulWidget {
  const InicioReporte({super.key, required this.controlador});
  final ControladorApp controlador;

  @override
  State<InicioReporte> createState() => _InicioReporteState();
}

class _InicioReporteState extends State<InicioReporte> {
  String _busqueda = '';
  String _estado = 'Todos';
  String _tipo = 'Todos';

  List<Reporte> get _filtrados {
    final query = _busqueda.trim().toLowerCase();
    return widget.controlador.reportes.where((r) {
      final texto =
          '${r.idReporte} ${r.tipo} ${r.descripcion} ${r.ubicacion} ${r.referencia ?? ''}'
              .toLowerCase();
      final coincideBusqueda = query.isEmpty || texto.contains(query);
      final coincideEstado = _estado == 'Todos' || r.estado == _estado;
      final coincideTipo = _tipo == 'Todos' || r.tipo == _tipo;
      return coincideBusqueda && coincideEstado && coincideTipo;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _filtrados;
    return RefreshIndicator(
      onRefresh: () async {
        final error = await widget.controlador.refrescarTodo();
        if (mounted && error != null)
          mostrarMensaje(context, error, error: true);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          const EncabezadoSeccion(
            'Mis reportes',
            subtitulo: 'Consulta el estado y seguimiento de las incidencias que has enviado.',
            icono: Icons.receipt_long_outlined,
          ),
          const SizedBox(height: 16),
          if (widget.controlador.colaReportes.isNotEmpty) ...[
            Text(
              'Guardados en este teléfono',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...widget.controlador.colaReportes.map(
              (r) => Card(
                child: ListTile(
                  leading: Icon(
                    r.estado == 'pendiente'
                        ? Icons.cloud_upload_outlined
                        : Icons.report_problem_outlined,
                  ),
                  title: Text(r.datos['tipo_rep']?.toString() ?? 'Reporte'),
                  subtitle: Text(
                    r.estado == 'pendiente'
                        ? 'Pendiente de envío · sin folio oficial\n${r.datos['dom_rep_1']}'
                        : 'Requiere revisión: ${r.error ?? 'No se pudo enviar.'}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Opciones del reporte local',
                    onSelected: (accion) async {
                      if (accion == 'enviar') {
                        await widget.controlador.sincronizarPendientes();
                      } else if (accion == 'descartar') {
                        final confirmado = await confirmarAccion(
                          context,
                          titulo: 'Eliminar copia local',
                          mensaje: 'Este reporte todavía no tiene folio oficial. Se eliminará de este teléfono y no podrá recuperarse.',
                          confirmar: 'Eliminar copia',
                          peligro: true,
                        );
                        if (confirmado)
                          await widget.controlador.descartarCopiaLocal(r.id);
                      }
                      if (mounted) setState(() {});
                    },
                    itemBuilder: (_) => [
                      if (r.estado == 'pendiente')
                        const PopupMenuItem(
                          value: 'enviar',
                          child: Text('Reintentar envío'),
                        ),
                      const PopupMenuItem(
                        value: 'descartar',
                        child: Text('Descartar copia local'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) => setState(() => _busqueda = v),
                    decoration: const InputDecoration(
                      hintText:
                          'Buscar por folio, tipo, descripción o ubicación',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _estado,
                          decoration: const InputDecoration(
                            labelText: 'Estado',
                          ),
                          items:
                              const [
                                    'Todos',
                                    'Pendiente',
                                    'Atendido',
                                    'Solucionado',
                                    'Cancelado',
                                    'Fallido',
                                  ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) =>
                              setState(() => _estado = v ?? 'Todos'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _tipo,
                          decoration: const InputDecoration(labelText: 'Tipo'),
                          items:
                              const [
                                    'Todos',
                                    'Fuga de agua',
                                    'Falta de suministro',
                                    'Agua turbia',
                                    'Falla en el medidor',
                                  ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(
                                        e,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) =>
                              setState(() => _tipo = v ?? 'Todos'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${filtrados.length} reporte${filtrados.length == 1 ? '' : 's'} visible${filtrados.length == 1 ? '' : 's'}',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (filtrados.isEmpty)
            const EstadoVacio(
              icono: Icons.search_off_rounded,
              titulo: 'No se encontraron reportes',
              mensaje: 'Cambia los filtros o registra una nueva incidencia.',
            )
          else
            ...filtrados.map(
              (reporte) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TarjetaReporte(
                  reporte: reporte,
                  alTocar: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetalleReporte(
                        controlador: widget.controlador,
                        reporte: reporte,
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
