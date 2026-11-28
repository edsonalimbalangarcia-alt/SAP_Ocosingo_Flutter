import 'dart:async';

import 'package:flutter/material.dart';

import '../modelos/ubicacion_reporte.dart';
import '../servicios/servicio_ubicacion.dart';

/// ===============================================================
/// BUSCADOR DE DIRECCIONES DE OCOSINGO
/// 01. Entrada de texto y validación
/// 02. Sugerencias con espera (debounce) para evitar tráfico excesivo
/// 03. Selección de coordenadas reales sin inventar puntos
/// ===============================================================
class BuscadorUbicacion extends StatefulWidget {
  const BuscadorUbicacion({
    super.key,
    required this.controller,
    required this.servicio,
    required this.onSeleccionada,
    required this.onCambioTexto,
    this.label = 'Colonia, calle o referencia',
  });

  final TextEditingController controller;
  final ServicioUbicacion servicio;
  final ValueChanged<UbicacionReporte> onSeleccionada;
  final VoidCallback onCambioTexto;
  final String label;

  @override
  State<BuscadorUbicacion> createState() => _BuscadorUbicacionState();
}

class _BuscadorUbicacionState extends State<BuscadorUbicacion> {
  Timer? _espera;
  int _consultaActual = 0;
  List<UbicacionReporte> _sugerencias = [];
  bool _consultando = false;
  bool _mostrar = false;
  String? _mensaje;

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  void _alEscribir(String texto) {
    widget.onCambioTexto();
    _espera?.cancel();
    final id = ++_consultaActual;
    setState(() {
      _sugerencias = [];
      _mensaje = null;
      _consultando = false;
      _mostrar = texto.trim().length >= 3;
    });
    if (!_mostrar) return;
    _espera = Timer(const Duration(milliseconds: 850), () async {
      if (!mounted || id != _consultaActual) return;
      setState(() => _consultando = true);
      try {
        final items = await widget.servicio.sugerir(texto);
        if (!mounted || id != _consultaActual) return;
        setState(() {
          _sugerencias = items;
          _mensaje = items.isEmpty
              ? 'Sin coincidencias. Prueba con otra colonia o marca el punto en el mapa.'
              : null;
        });
      } catch (_) {
        if (!mounted || id != _consultaActual) return;
        setState(() {
          _mensaje = 'No se pudo consultar lugares. Puedes marcar el punto en el mapa.';
        });
      } finally {
        if (mounted && id == _consultaActual) {
          setState(() => _consultando = false);
        }
      }
    });
  }

  void _elegir(UbicacionReporte ubicacion) {
    _espera?.cancel();
    _consultaActual++;
    widget.onSeleccionada(ubicacion);
    setState(() {
      _mostrar = false;
      _sugerencias = [];
      _consultando = false;
      _mensaje = null;
    });
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          maxLength: 80,
          onChanged: _alEscribir,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: 'Ej. Magisterial, Ocosingo',
            prefixIcon: const Icon(Icons.location_on_outlined),
            suffixIcon: _consultando
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
          validator: (value) => (value ?? '').trim().length < 4
              ? 'Escribe una dirección de al menos cuatro caracteres.'
              : null,
        ),
        if (_mostrar && _sugerencias.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 250),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _sugerencias.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = _sugerencias[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_outlined),
                    title: Text(
                      item.texto,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      item.esReferenciaAproximada
                          ? 'Referencia aproximada: ajusta el marcador en el mapa.'
                          : 'Seleccionar ubicación en el mapa',
                    ),
                    onTap: () => _elegir(item),
                  );
                },
              ),
            ),
          ),
        if (_mostrar && _mensaje != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Text(
              _mensaje!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
