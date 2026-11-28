import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../controladores/controlador_app.dart';
import '../../modelos/ubicacion_reporte.dart';
import '../../servicios/servicio_ubicacion.dart';
import '../../servicios/servicio_fotos.dart';
import '../../tema/colores_app.dart';
import '../../widgets/mapa_ocosingo.dart';
import '../../widgets/buscador_ubicacion.dart';
import '../../widgets/widgets_sap.dart';

class CrearReporte extends StatefulWidget {
  const CrearReporte({super.key, required this.controlador, this.alGuardar});
  final ControladorApp controlador;
  final VoidCallback? alGuardar;

  @override
  State<CrearReporte> createState() => _CrearReporteState();
}

class _CrearReporteState extends State<CrearReporte> {
  final _form = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  final _ubicacion = TextEditingController();
  final _referencia = TextEditingController();
  final _servicioUbicacion = const ServicioUbicacion();
  String _tipo = 'Fuga de agua';
  UbicacionReporte? _punto;
  final ImagePicker _selectorFotos = ImagePicker();
  final List<XFile> _fotos = [];
  bool _buscando = false;
  int _ultimaSeleccion = 0;

  @override
  void initState() {
    super.initState();
    _recuperarSeleccionInterrumpida();
  }

  // Android puede interrumpir la pantalla mientras se abre la cámara.
  Future<void> _recuperarSeleccionInterrumpida() async {
    try {
      final datos = await _selectorFotos.retrieveLostData();
      if (mounted && !datos.isEmpty && datos.files != null) {
        setState(() => _fotos.addAll(datos.files!.take(4)));
      }
    } catch (_) {
      // El usuario puede seleccionar las fotografías nuevamente.
    }
  }

  @override
  void dispose() {
    _descripcion.dispose();
    _ubicacion.dispose();
    _referencia.dispose();
    super.dispose();
  }

  void _usarDomicilio() {
    _ultimaSeleccion++;
    final cliente = widget.controlador.cliente;
    if (cliente == null) return;
    setState(() {
      _ubicacion.text = cliente.domicilioPrincipal;
      _referencia.text = cliente.domicilioAlterno ?? '';
      _punto =
          cliente.tieneUbicacion &&
              _servicioUbicacion.estaDentroDeOcosingo(
                cliente.latitud!,
                cliente.longitud!,
              )
          ? UbicacionReporte(
              texto: cliente.domicilioPrincipal,
              latitud: cliente.latitud!,
              longitud: cliente.longitud!,
            )
          : null;
    });
    mostrarMensaje(
      context,
      _punto == null
          ? 'Domicilio copiado. Busca la dirección o marca el punto en el mapa para guardarlo.'
          : 'Domicilio y coordenadas guardadas cargados en el mapa.',
    );
  }

  Future<void> _usarMiUbicacion() async {
    final solicitud = ++_ultimaSeleccion;
    setState(() => _buscando = true);
    try {
      final ubicacion = await _servicioUbicacion.obtenerUbicacionActual();
      if (!mounted || solicitud != _ultimaSeleccion) return;
      setState(() {
        _punto = ubicacion;
        if (ubicacion.texto.trim().isNotEmpty) {
          _ubicacion.text = _limpiarDireccion(ubicacion.texto);
        }
      });
      mostrarMensaje(context, 'Tu ubicación quedó marcada en el mapa.');
    } catch (e) {
      if (mounted) mostrarMensaje(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _buscarUbicacion() async {
    if (_ubicacion.text.trim().length < 4) {
      mostrarMensaje(
        context,
        'Escribe una colonia, calle o referencia para buscar.',
        error: true,
      );
      return;
    }
    setState(() => _buscando = true);
    try {
      final resultados = await _servicioUbicacion.buscar(_ubicacion.text);
      if (!mounted) return;
      final elegido = await showModalBottomSheet<UbicacionReporte>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resultados dentro de Ocosingo',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selecciona el punto que mejor coincida con tu referencia.',
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: resultados.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final r = resultados[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: ColoresApp.azulMedio,
                        ),
                        title: Text(
                          r.texto,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: r.esReferenciaAproximada
                            ? const Text(
                                'Referencia aproximada: ajusta el marcador.',
                              )
                            : null,
                        onTap: () => Navigator.pop(context, r),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (elegido != null && mounted) {
        _seleccionarResultado(elegido);
      }
    } catch (e) {
      if (mounted) mostrarMensaje(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  // ===== GUARDAR SELECCIÓN DEL BUSCADOR =====
  void _seleccionarResultado(UbicacionReporte lugar) {
    _ultimaSeleccion++;
    setState(() {
      _punto = lugar;
      _ubicacion.text = _limpiarDireccion(lugar.texto);
    });
    if (lugar.esReferenciaAproximada) {
      mostrarMensaje(
        context,
        'Es un punto de referencia. Toca el mapa para marcar la ubicación exacta del reporte.',
      );
    }
  }

  // ===== SELECCIÓN MANUAL Y DIRECCIÓN DE RESPALDO =====
  Future<void> _ajustarPunto(double latitud, double longitud) async {
    final solicitud = ++_ultimaSeleccion;
    if (!_servicioUbicacion.estaDentroDeOcosingo(latitud, longitud)) {
      mostrarMensaje(
        context,
        'Ese punto está fuera de la zona permitida de Ocosingo. Selecciona una ubicación dentro del área mostrada.',
        error: true,
      );
      return;
    }

    final textoActual = _ubicacion.text.trim();
    setState(() {
      _punto = UbicacionReporte(
        texto: textoActual.isEmpty
            ? 'Punto seleccionado en el mapa'
            : textoActual,
        latitud: latitud,
        longitud: longitud,
      );
      _buscando = true;
    });

    // Si ya escribiste la dirección, el marcador es suficiente y no
    // depende de una búsqueda inversa por internet.
    if (textoActual.isNotEmpty) {
      if (mounted) setState(() => _buscando = false);
      mostrarMensaje(context, 'Punto marcado y dirección conservada.');
      return;
    }

    try {
      final ubicacion = await _servicioUbicacion.direccionDesdePunto(
        latitud,
        longitud,
      );
      if (!mounted || solicitud != _ultimaSeleccion) return;
      setState(() {
        _punto = UbicacionReporte(
          texto: textoActual.isEmpty ? ubicacion.texto : textoActual,
          latitud: latitud,
          longitud: longitud,
        );
        if (textoActual.isEmpty) {
          _ubicacion.text = _limpiarDireccion(ubicacion.texto);
        }
      });
      mostrarMensaje(context, 'Punto marcado correctamente.');
    } catch (_) {
      if (!mounted || solicitud != _ultimaSeleccion) return;
      // Conserva el marcador aunque no funcione Nominatim: no invalida el reporte.
      mostrarMensaje(
        context,
        'Punto marcado en el mapa. Escribe tu colonia o referencia si no se obtuvo la dirección.',
      );
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  String _limpiarDireccion(String value) {
    var text = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length > 80) text = text.substring(0, 80).trim();
    return text;
  }

  // ===== SELECCIÓN DE HASTA CUATRO FOTOGRAFÍAS =====
  Future<void> _seleccionarFotos({required ImageSource origen}) async {
    try {
      if (_fotos.length >= 4) {
        mostrarMensaje(
          context,
          'Solo se permiten cuatro fotografías.',
          error: true,
        );
        return;
      }
      final disponibles = 4 - _fotos.length;
      late final List<XFile> seleccion;
      if (origen == ImageSource.camera) {
        final foto = await _selectorFotos.pickImage(
          source: ImageSource.camera,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 78,
        );
        seleccion = foto == null ? <XFile>[] : <XFile>[foto];
      } else {
        seleccion = await _selectorFotos.pickMultiImage(
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 78,
          limit: disponibles == 1 ? null : disponibles,
        );
      }

      if (!mounted) return;
      if (seleccion.isEmpty) return;
      if (seleccion.length > disponibles) {
        mostrarMensaje(
          context,
          'Superaste el límite de 4 fotografías.',
          error: true,
        );
        return;
      }
      setState(() => _fotos.addAll(seleccion));
    } catch (error) {
      if (mounted)
        mostrarMensaje(
          context,
          'No se pudieron seleccionar las fotos: $error',
          error: true,
        );
    }
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    if (_fotos.isEmpty || _fotos.length > 4) {
      mostrarMensaje(
        context,
        'Debes incluir entre 1 y 4 fotografías.',
        error: true,
      );
      return;
    }

    List<String> fotosLocales;
    try {
      fotosLocales = await const ServicioFotos().guardar(_fotos);
    } catch (error) {
      if (mounted) mostrarMensaje(context, '$error', error: true);
      return;
    }

    // El mapa es una ayuda opcional. Si Nominatim/OpenStreetMap no está
    // disponible, el cliente puede enviar el reporte con la ubicación textual.
    // La API acepta latitud y longitud nulas.
    final error = await widget.controlador.crearReporte(
      tipo: _tipo,
      descripcion: _descripcion.text,
      ubicacion: _ubicacion.text,
      referencia: _referencia.text,
      latitud: _punto?.latitud,
      longitud: _punto?.longitud,
      fotosLocales: fotosLocales,
    );
    if (!mounted) {
      if (error != null) {
        await const ServicioFotos().eliminar(fotosLocales);
      }
      return;
    }
    if (error == null) {
      _descripcion.clear();
      _referencia.clear();
      setState(() {
        _fotos.clear();
        _ubicacion.text = widget.controlador.cliente?.domicilioPrincipal ?? '';
        _punto = null;
      });
      mostrarMensaje(context, widget.controlador.ultimoResultadoReporte);
      widget.alGuardar?.call();
    } else {
      // No quedó en SQLite: descartar las copias de fotos recién creadas.
      await const ServicioFotos().eliminar(fotosLocales);
      if (mounted) mostrarMensaje(context, error, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
      children: [
        const EncabezadoSeccion(
          'Nuevo reporte',
          subtitulo: 'Registra una incidencia del servicio de agua potable para que el administrador pueda atenderla.',
          icono: Icons.add_location_alt_outlined,
        ),
        const SizedBox(height: 16),
        Form(
          key: _form,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1. Tipo de incidencia',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _tipo,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.water_drop_outlined),
                          labelText: 'Tipo de reporte',
                        ),
                        items:
                            const [
                                  'Fuga de agua',
                                  'Falta de suministro',
                                  'Agua turbia',
                                  'Falla en el medidor',
                                ]
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                        onChanged: (v) => setState(() => _tipo = v ?? _tipo),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descripcion,
                        maxLines: 4,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          labelText: 'Describe lo que sucede',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (v) => (v ?? '').trim().length < 8
                            ? 'Describe la incidencia con al menos 8 caracteres.'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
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
                              '2. Ubicación',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _usarDomicilio,
                            icon: const Icon(Icons.home_outlined),
                            label: const Text('Mi domicilio'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: _buscando ? null : _usarMiUbicacion,
                          icon: const Icon(Icons.my_location_rounded),
                          label: const Text('Usar mi ubicación actual'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Puedes usar GPS, buscar una colonia o tocar el mapa. Si no hay internet, escribe la dirección: el reporte se guardará en el teléfono.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      // ===== BÚSQUEDA CON SUGERENCIAS Y PUNTO SELECCIONADO =====
                      BuscadorUbicacion(
                        controller: _ubicacion,
                        servicio: _servicioUbicacion,
                        label: 'Colonia, calle o referencia',
                        onCambioTexto: () {
                          _ultimaSeleccion++;
                          setState(() => _punto = null);
                        },
                        onSeleccionada: _seleccionarResultado,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _buscando ? null : _buscarUbicacion,
                          icon: _buscando
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.map_outlined),
                          label: Text(
                            _punto == null
                                ? 'Buscar en el mapa (opcional)'
                                : 'Cambiar punto en el mapa',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      MapaOcosingo(
                        latitud: _punto?.latitud,
                        longitud: _punto?.longitud,
                        alTocar: _ajustarPunto,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            _punto == null
                                ? Icons.info_outline_rounded
                                : Icons.verified_rounded,
                            size: 18,
                            color: _punto == null
                                ? ColoresApp.advertencia
                                : ColoresApp.exito,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              _punto == null
                                  ? 'Puedes usar GPS, buscar una dirección o tocar el mapa para marcar el lugar.'
                                  : _punto!.esReferenciaAproximada
                                  ? 'Referencia aproximada: ajusta el marcador al lugar exacto del reporte.'
                                  : 'Punto registrado dentro de la zona permitida de Ocosingo.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _referencia,
                        maxLength: 80,
                        decoration: const InputDecoration(
                          labelText: 'Referencia adicional (opcional)',
                          hintText: 'Ej. frente al deportivo, casa azul',
                          prefixIcon: Icon(Icons.signpost_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // ===== FOTOGRAFÍAS DE EVIDENCIA =====
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '3. Evidencia fotográfica',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Agrega de 1 a 4 fotos. Se conservarán en el teléfono si no hay internet.',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _fotos.length >= 4
                                ? null
                                : () => _seleccionarFotos(
                                    origen: ImageSource.gallery,
                                  ),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Galería'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _fotos.length >= 4
                                ? null
                                : () => _seleccionarFotos(
                                    origen: ImageSource.camera,
                                  ),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Cámara'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('${_fotos.length} de 4 imágenes'),
                      if (_fotos.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (var i = 0; i < _fotos.length; i++)
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      File(_fotos[i].path),
                                      width: 94,
                                      height: 94,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: IconButton.filledTonal(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Quitar fotografía',
                                      onPressed: () =>
                                          setState(() => _fotos.removeAt(i)),
                                      icon: const Icon(Icons.close, size: 17),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: widget.controlador.cargando ? null : _guardar,
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Guardar y enviar reporte'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
