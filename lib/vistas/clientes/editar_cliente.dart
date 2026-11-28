import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../modelos/cliente.dart';
import '../../modelos/ubicacion_reporte.dart';
import '../../servicios/servicio_ubicacion.dart';
import '../../widgets/buscador_ubicacion.dart';
import '../../widgets/mapa_ocosingo.dart';
import '../../widgets/widgets_sap.dart';

class EditarCliente extends StatefulWidget {
  const EditarCliente({super.key, required this.controlador});
  final ControladorApp controlador;

  @override
  State<EditarCliente> createState() => _EditarClienteState();
}

class _EditarClienteState extends State<EditarCliente> {
  final _form = GlobalKey<FormState>();
  final _ubicaciones = const ServicioUbicacion();
  late final TextEditingController _telefono;
  late final TextEditingController _domicilio;
  late final TextEditingController _alterno;
  UbicacionReporte? _punto;
  bool _buscando = false;
  int _seleccion = 0;

  @override
  void initState() {
    super.initState();
    final c = widget.controlador.cliente!;
    _telefono = TextEditingController(text: c.telefono);
    _domicilio = TextEditingController(text: c.domicilioPrincipal);
    _alterno = TextEditingController(text: c.domicilioAlterno ?? '');
    if (c.tieneUbicacion &&
        _ubicaciones.estaDentroDeOcosingo(c.latitud!, c.longitud!)) {
      _punto = UbicacionReporte(
        texto: c.domicilioPrincipal,
        latitud: c.latitud!,
        longitud: c.longitud!,
      );
    }
  }

  @override
  void dispose() {
    _telefono.dispose();
    _domicilio.dispose();
    _alterno.dispose();
    super.dispose();
  }

  String _cortar(String texto) {
    final normalizado = texto.replaceAll(RegExp(r'\s+'), ' ').trim();
    return normalizado.length <= 80
        ? normalizado
        : normalizado.substring(0, 80).trim();
  }

  void _seleccionar(UbicacionReporte punto) {
    _seleccion++;
    setState(() {
      _punto = punto;
      _domicilio.text = _cortar(punto.texto);
    });
    if (punto.esReferenciaAproximada) {
      mostrarMensaje(
        context,
        'Referencia aproximada. Toca el mapa sobre tu domicilio exacto antes de guardar.',
      );
    }
  }

  // ===== BUSCAR DIRECCIÓN Y ELEGIR ENTRE RESULTADOS =====
  Future<void> _buscar() async {
    final texto = _domicilio.text.trim();
    if (texto.length < 3) {
      mostrarMensaje(
        context,
        'Escribe primero tu colonia o calle.',
        error: true,
      );
      return;
    }
    final id = ++_seleccion;
    setState(() => _buscando = true);
    try {
      final ubicaciones = await _ubicaciones.buscar(texto);
      if (!mounted || id != _seleccion) return;
      final elegida = await showModalBottomSheet<UbicacionReporte>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text('Selecciona tu domicilio'),
                subtitle: Text(
                  'La opción elegida guardará la ubicación en el mapa.',
                ),
              ),
              for (final ubicacion in ubicaciones)
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(ubicacion.texto),
                  onTap: () => Navigator.pop(context, ubicacion),
                ),
            ],
          ),
        ),
      );
      if (elegida != null && mounted && id == _seleccion) {
        _seleccionar(elegida);
      }
    } catch (error) {
      if (mounted && id == _seleccion) {
        mostrarMensaje(context, error.toString(), error: true);
      }
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  // ===== GPS Y SELECCIÓN MANUAL DE PUNTO =====
  Future<void> _usarGps() async {
    final id = ++_seleccion;
    setState(() => _buscando = true);
    try {
      final encontrado = await _ubicaciones.obtenerUbicacionActual();
      if (mounted && id == _seleccion) _seleccionar(encontrado);
    } catch (error) {
      if (mounted && id == _seleccion) {
        mostrarMensaje(context, error.toString(), error: true);
      }
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _tocarMapa(double latitud, double longitud) async {
    if (!_ubicaciones.estaDentroDeOcosingo(latitud, longitud)) {
      mostrarMensaje(
        context,
        'Selecciona un punto dentro del área de Ocosingo.',
        error: true,
      );
      return;
    }
    final id = ++_seleccion;
    final puntoSeguro = UbicacionReporte(
      texto: _domicilio.text.trim().isEmpty
          ? 'Ubicación marcada en Ocosingo'
          : _domicilio.text.trim(),
      latitud: latitud,
      longitud: longitud,
    );
    setState(() {
      _punto = puntoSeguro;
      _buscando = true;
    });
    // Al marcar un punto con domicilio escrito, guardar al instante.
    // No necesitamos Internet para convertir las coordenadas a texto.
    if (_domicilio.text.trim().isNotEmpty) {
      if (mounted) setState(() => _buscando = false);
      mostrarMensaje(
        context,
        'Punto del domicilio seleccionado. Guarda los cambios.',
      );
      return;
    }
    try {
      final resultado = await _ubicaciones.direccionDesdePunto(
        latitud,
        longitud,
      );
      if (mounted && id == _seleccion && _domicilio.text.trim().isEmpty) {
        _seleccionar(resultado);
      }
    } catch (_) {
      // Si falla internet, conservar latitud y longitud marcadas.
      if (mounted && _domicilio.text.trim().isEmpty) {
        mostrarMensaje(context, 'Escribe una referencia para este punto.');
      }
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  // ===== GUARDAR TEXTO Y COORDENADAS EN EL PERFIL =====
  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    if (_punto?.esReferenciaAproximada == true) {
      mostrarMensaje(
        context,
        'La referencia es aproximada. Marca en el mapa la ubicación exacta de tu domicilio antes de guardar.',
        error: true,
      );
      return;
    }
    final actual = widget.controlador.cliente!;
    final actualizado = actual.copiar(
      telefono: _telefono.text.trim(),
      domicilioPrincipal: _domicilio.text.trim(),
      domicilioAlterno: _alterno.text.trim(),
      limpiarDomicilioAlterno: _alterno.text.trim().isEmpty,
      limpiarUbicacion: _punto == null,
      latitud: _punto?.latitud,
      longitud: _punto?.longitud,
    );
    final error = await widget.controlador.actualizarPerfil(actualizado);
    if (!mounted) return;
    if (error == null) {
      mostrarMensaje(context, 'Domicilio y datos guardados correctamente.');
      Navigator.pop(context);
    } else {
      mostrarMensaje(context, error, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar mis datos')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const EncabezadoSeccion(
            'Información de contacto',
            subtitulo: 'Selecciona tu domicilio para conservar un punto utilizable en futuros reportes.',
            icono: Icons.manage_accounts_outlined,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _telefono,
                      keyboardType: TextInputType.phone,
                      maxLength: 20,
                      decoration: const InputDecoration(
                        labelText: 'Teléfono',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (v) =>
                          (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
                          ? 'Escribe un teléfono válido.'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    // ===== DOMICILIO CON AUTOCOMPLETADO =====
                    BuscadorUbicacion(
                      controller: _domicilio,
                      servicio: _ubicaciones,
                      label: 'Domicilio principal',
                      onCambioTexto: () {
                        _seleccion++;
                        setState(() => _punto = null);
                      },
                      onSeleccionada: _seleccionar,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _buscando ? null : _buscar,
                          icon: const Icon(Icons.search),
                          label: const Text('Buscar dirección'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _buscando ? null : _usarGps,
                          icon: const Icon(Icons.my_location),
                          label: const Text('Usar GPS'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    MapaOcosingo(
                      latitud: _punto?.latitud,
                      longitud: _punto?.longitud,
                      alTocar: _tocarMapa,
                    ),
                    const SizedBox(height: 9),
                    Text(
                      _punto == null
                          ? 'Puedes guardar la dirección escrita, pero para usarla en el mapa debes elegir una sugerencia o marcar un punto.'
                          : _punto!.esReferenciaAproximada
                          ? 'Punto aproximado. Toca el mapa sobre tu domicilio exacto antes de guardar.'
                          : 'Ubicación seleccionada. Se guardarán las coordenadas con tu domicilio.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _alterno,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'Referencia adicional (opcional)',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: widget.controlador.cargando ? null : _guardar,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Guardar cambios'),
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
