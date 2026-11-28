import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../configuracion/configuracion_app.dart';
import '../tema/colores_app.dart';

// ===== MAPA INTERACTIVO DE OCOSINGO =====
// Muestra un punto y permite marcarlo con un toque.
// Las imágenes del mapa requieren internet; las coordenadas pueden guardarse
// en el reporte incluso si la geocodificación inversa está temporalmente caída.
class MapaOcosingo extends StatefulWidget {
  const MapaOcosingo({
    super.key,
    this.latitud,
    this.longitud,
    this.alTocar,
    this.altura = 280,
  });

  final double? latitud;
  final double? longitud;
  final Future<void> Function(double latitud, double longitud)? alTocar;
  final double altura;

  @override
  State<MapaOcosingo> createState() => _MapaOcosingoState();
}

class _MapaOcosingoState extends State<MapaOcosingo> {
  final MapController _controlador = MapController();
  bool _listo = false;

  LatLng get _punto => LatLng(
    widget.latitud ?? ConfiguracionApp.ocosingoLatitud,
    widget.longitud ?? ConfiguracionApp.ocosingoLongitud,
  );

  @override
  void didUpdateWidget(covariant MapaOcosingo anterior) {
    super.didUpdateWidget(anterior);

    final cambio =
        anterior.latitud != widget.latitud ||
        anterior.longitud != widget.longitud;
    if (cambio && widget.latitud != null && widget.longitud != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _listo) _controlador.move(_punto, 16);
      });
    }
  }

  void _acercar(double diferencia) {
    if (!_listo) return;
    final actual = _controlador.camera.zoom;
    final nuevoZoom = (actual + diferencia).clamp(11.0, 19.0).toDouble();
    _controlador.move(_controlador.camera.center, nuevoZoom);
  }

  void _centrar() {
    if (_listo) _controlador.move(_punto, 15);
  }

  // ===== CONTROLES DE MAPA Y MARCADOR =====
  @override
  Widget build(BuildContext context) {
    final limite = LatLngBounds(
      const LatLng(ConfiguracionApp.limiteSur, ConfiguracionApp.limiteOeste),
      const LatLng(ConfiguracionApp.limiteNorte, ConfiguracionApp.limiteEste),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: widget.altura,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _controlador,
              options: MapOptions(
                initialCenter: _punto,
                initialZoom: widget.latitud == null ? 13.2 : 16,
                minZoom: 11,
                maxZoom: 19,
                cameraConstraint: CameraConstraint.contain(bounds: limite),
                onMapReady: () {
                  _listo = true;
                },
                onTap: widget.alTocar == null
                    ? null
                    : (_, punto) async {
                        await widget.alTocar!(punto.latitude, punto.longitude);
                      },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'mx.edu.utselva.sapocosingo',
                ),
                if (widget.latitud != null && widget.longitud != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _punto,
                        width: 48,
                        height: 48,
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: ColoresApp.azulMedio,
                          size: 44,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (widget.alTocar != null)
              Positioned(
                left: 10,
                top: 10,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B1320).withValues(alpha: .82),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Toca el mapa para marcar una ubicación',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 8,
              top: 8,
              child: Column(
                children: [
                  _boton(Icons.add_rounded, 'Acercar', () => _acercar(1)),
                  const SizedBox(height: 5),
                  _boton(Icons.remove_rounded, 'Alejar', () => _acercar(-1)),
                  const SizedBox(height: 5),
                  _boton(Icons.center_focus_strong, 'Centrar mapa', _centrar),
                ],
              ),
            ),
            Positioned(
              left: 8,
              bottom: 7,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .94),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 10, color: Color(0xFF26364A)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boton(IconData icono, String descripcion, VoidCallback accion) {
    return Material(
      elevation: 2,
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: IconButton(
        tooltip: descripcion,
        onPressed: accion,
        color: const Color(0xFF26364A),
        icon: Icon(icono, size: 19),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }
}
