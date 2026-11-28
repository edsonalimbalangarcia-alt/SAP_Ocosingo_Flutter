import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../modelos/historial_reporte.dart';
import '../../modelos/reporte.dart';
import '../../servicios/servicio_ubicacion.dart';
import '../../tema/colores_app.dart';
import '../../widgets/mapa_ocosingo.dart';
import '../../widgets/widgets_sap.dart';

class DetalleReporte extends StatefulWidget {
  const DetalleReporte({
    super.key,
    required this.controlador,
    required this.reporte,
  });
  final ControladorApp controlador;
  final Reporte reporte;

  @override
  State<DetalleReporte> createState() => _DetalleReporteState();
}

class _DetalleReporteState extends State<DetalleReporte> {
  late Reporte _reporte;
  late Future<List<HistorialReporte>> _historial;
  final _ubicacion = const ServicioUbicacion();

  @override
  void initState() {
    super.initState();
    _reporte = widget.reporte;
    _historial = widget.controlador.historialReporte(_reporte.idReporte);
  }

  Future<void> _cancelar() async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Cancelar reporte',
      mensaje: 'Solo se puede cancelar un reporte mientras permanece Pendiente. Esta acción quedará visible para el administrador.',
      confirmar: 'Cancelar reporte',
      peligro: true,
    );
    if (!ok) return;
    final error = await widget.controlador.cancelarReporte(_reporte.idReporte);
    if (!mounted) return;
    if (error == null) {
      final actualizado = widget.controlador.reportes.firstWhere(
        (r) => r.idReporte == _reporte.idReporte,
      );
      setState(() {
        _reporte = actualizado;
        _historial = widget.controlador.historialReporte(_reporte.idReporte);
      });
      mostrarMensaje(context, 'Reporte cancelado.');
    } else {
      mostrarMensaje(context, error, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('REP-${_reporte.idReporte}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _reporte.tipo,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 10),
                      EtiquetaEstado(estado: _reporte.estado),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Registrado el ${formatoFecha(_reporte.fecha)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Divider(height: 28),
                  _Dato(
                    icono: Icons.description_outlined,
                    titulo: 'Descripción',
                    texto: _reporte.descripcion,
                  ),
                  const SizedBox(height: 16),
                  _Dato(
                    icono: Icons.location_on_outlined,
                    titulo: 'Ubicación',
                    texto: _reporte.ubicacion,
                  ),
                  if (_reporte.referencia != null) ...[
                    const SizedBox(height: 12),
                    _Dato(
                      icono: Icons.signpost_outlined,
                      titulo: 'Referencia',
                      texto: _reporte.referencia!,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_reporte.tienePunto) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    MapaOcosingo(
                      latitud: _reporte.latitud,
                      longitud: _reporte.longitud,
                      altura: 220,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _ubicacion.abrirEnMapa(
                          texto: _reporte.ubicacion,
                          latitud: _reporte.latitud,
                          longitud: _reporte.longitud,
                        ),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Abrir mapa'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          const EncabezadoSeccion(
            'Seguimiento',
            subtitulo: 'Cambios de estado realizados sobre tu reporte.',
            icono: Icons.timeline_rounded,
          ),
          const SizedBox(height: 10),
          FutureBuilder<List<HistorialReporte>>(
            future: _historial,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
              final historial = snapshot.data ?? const <HistorialReporte>[];
              if (historial.isEmpty) {
                return Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.circle,
                      color: colorEstado(_reporte.estado),
                      size: 16,
                    ),
                    title: Text(
                      _reporte.estado,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: const Text('Estado actual del reporte'),
                  ),
                );
              }
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: historial.map((h) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 13,
                              height: 13,
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: colorEstado(h.estadoNuevo),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    h.estadoNuevo,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    formatoFechaHora(h.fecha),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
          if (_reporte.puedeCancelar) ...[
            const SizedBox(height: 18),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: ColoresApp.peligro,
                side: const BorderSide(color: ColoresApp.peligro),
              ),
              onPressed: widget.controlador.cargando ? null : _cancelar,
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancelar reporte pendiente'),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.titulo, required this.texto});
  final IconData icono;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, color: ColoresApp.azulMedio, size: 21),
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
    );
  }
}
