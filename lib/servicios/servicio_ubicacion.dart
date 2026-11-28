import 'dart:convert';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../configuracion/configuracion_app.dart';
import '../modelos/ubicacion_reporte.dart';
import 'referencias_ocosingo.dart';

class ServicioUbicacion {
  const ServicioUbicacion();

  // ==============================================================
  // 01. BÚSQUEDA CON SUGERENCIAS: PHOTON / OPENSTREETMAP
  // Photon está diseñado para búsquedas mientras se escribe.
  // No usar Nominatim público para autocompletado.
  // ==============================================================
  static final Map<String, List<UbicacionReporte>> _cache = {};

  Map<String, String> get _headers => const {
    'User-Agent': ConfiguracionApp.agenteNominatim,
    'Accept': 'application/json',
    'Accept-Language': 'es-MX,es;q=0.9',
  };

  /// Sugerencias en línea. El widget aplica debounce para reducir consultas.
  Future<List<UbicacionReporte>> sugerir(String texto) async {
    final consulta = texto.trim();
    if (consulta.length < 3) return [];
    final llave = consulta.toLowerCase();
    if (_cache.containsKey(llave)) return _cache[llave]!;

    // 01. Buscar primero las referencias comprobadas en Ocosingo.
    // Se muestran inmediatamente, aunque Photon esté caído o no
    // tenga indexado el nombre exacto de una colonia o institución.
    final referencias = sugerirReferenciasOcosingo(consulta);
    if (referencias.isNotEmpty) return referencias;

    // 02. Buscar el resto de lugares mediante Photon.
    final resultados = await _buscarPhoton(consulta, acotado: true);
    if (_cache.length >= 40) _cache.remove(_cache.keys.first);
    _cache[llave] = resultados;
    return resultados;
  }

  /// Búsqueda explícita. Si OSM no conoce una colonia por nombre,
  /// se puede ubicar con un toque sobre el mapa sin inventar coordenadas.
  Future<List<UbicacionReporte>> buscar(String texto) async {
    final consulta = texto.trim();
    if (consulta.length < 3) {
      throw const UbicacionException(
        'Escribe al menos tres letras de la colonia o calle.',
      );
    }

    try {
      final inicial = await sugerir(consulta);
      if (inicial.isNotEmpty) return inicial;
      final ampliados = await _buscarPhoton(
        _completarConsulta(consulta),
        acotado: false,
      );
      if (ampliados.isNotEmpty) return ampliados;
    } catch (_) {
      // Continuar con una búsqueda puntual de respaldo, no autocompletado.
    }

    // Sin usar el servidor público de Nominatim: no admite autocompletado.
    try {
      final alternativos = await _buscarPhoton(consulta, acotado: false);
      if (alternativos.isNotEmpty) return alternativos;
    } catch (_) {
      // La dirección escrita y el marcador manual siguen disponibles.
    }
    throw const UbicacionException(
      'No se encontraron lugares con ese nombre. Puedes escribir la dirección y tocar el punto exacto en el mapa.',
    );
  }

  Future<List<UbicacionReporte>> _buscarPhoton(
    String consulta, {
    required bool acotado,
  }) async {
    final parametros = <String, String>{
      'q': consulta,
      'limit': '8',
      'lang': 'es',
      'lat': ConfiguracionApp.ocosingoLatitud.toString(),
      'lon': ConfiguracionApp.ocosingoLongitud.toString(),
      'zoom': '13',
      'countrycode': 'MX',
    };
    if (acotado) {
      // Photon: bbox = oeste, sur, este, norte (orden distinto de Nominatim).
      parametros['bbox'] =
          '${ConfiguracionApp.limiteOeste},${ConfiguracionApp.limiteSur},'
          '${ConfiguracionApp.limiteEste},${ConfiguracionApp.limiteNorte}';
    }
    final uri = Uri.https('photon.komoot.io', '/api/', parametros);
    final response = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 11));
    if (response.statusCode != 200) {
      throw const UbicacionException(
        'El buscador de lugares no responde. Usa el mapa.',
      );
    }
    final data = jsonDecode(response.body);
    if (data is! Map || data['features'] is! List) return [];
    final resultados = <UbicacionReporte>[];
    final puntos = <String>{};
    for (final feature in data['features'] as List) {
      if (feature is! Map || feature['geometry'] is! Map) continue;
      final geometry = feature['geometry'] as Map;
      final coords = geometry['coordinates'];
      if (coords is! List || coords.length < 2) continue;
      final lon = _numero(coords[0]);
      final lat = _numero(coords[1]);
      if (lat == null || lon == null || !estaDentroDeOcosingo(lat, lon)) {
        continue;
      }
      final props = feature['properties'];
      if (props is! Map) continue;
      final nombre = _etiquetaPhoton(props);
      if (nombre.isEmpty) continue;
      final llave = '${lat.toStringAsFixed(5)},${lon.toStringAsFixed(5)}';
      if (puntos.add(llave)) {
        resultados.add(
          UbicacionReporte(texto: nombre, latitud: lat, longitud: lon),
        );
      }
    }
    return resultados;
  }

  String _etiquetaPhoton(Map props) {
    final partes = <String>[];
    for (final llave in [
      'name',
      'street',
      'housenumber',
      'district',
      'suburb',
      'city',
      'county',
      'state',
    ]) {
      final value = props[llave]?.toString().trim() ?? '';
      if (value.isEmpty ||
          partes.any((e) => e.toLowerCase() == value.toLowerCase())) {
        continue;
      }
      partes.add(value);
    }
    if (!partes.any((x) => x.toLowerCase().contains('ocosingo'))) {
      partes.add('Ocosingo');
    }
    if (!partes.any((x) => x.toLowerCase().contains('chiapas'))) {
      partes.add('Chiapas');
    }
    return partes.join(', ');
  }

  double? _numero(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse(value.toString());

  // ===== GEOCODIFICACIÓN INVERSA CON PHOTON =====
  Future<UbicacionReporte> direccionDesdePunto(
    double latitud,
    double longitud,
  ) async {
    if (!estaDentroDeOcosingo(latitud, longitud)) {
      throw const UbicacionException(
        'El punto seleccionado está fuera de la zona de servicio de Ocosingo.',
      );
    }
    final uri = Uri.https('photon.komoot.io', '/reverse', {
      'lat': latitud.toString(),
      'lon': longitud.toString(),
      'lang': 'es',
      'limit': '1',
      'radius': '1',
    });
    final response = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 11));
    if (response.statusCode != 200) {
      throw const UbicacionException(
        'No fue posible reconocer esa dirección. Conserva el punto del mapa.',
      );
    }
    final data = jsonDecode(response.body);
    if (data is! Map ||
        data['features'] is! List ||
        (data['features'] as List).isEmpty) {
      throw const UbicacionException(
        'No encontramos el nombre de ese lugar, pero el marcador sigue siendo válido.',
      );
    }
    final primero = (data['features'] as List).first;
    if (primero is! Map || primero['properties'] is! Map) {
      throw const UbicacionException(
        'No hay nombre registrado para este punto.',
      );
    }
    final nombre = _etiquetaPhoton(primero['properties'] as Map);
    if (nombre.isEmpty) {
      throw const UbicacionException(
        'No hay dirección de referencia para este punto.',
      );
    }
    return UbicacionReporte(
      texto: nombre,
      latitud: latitud,
      longitud: longitud,
    );
  }

  Future<UbicacionReporte> obtenerUbicacionActual() async {
    final servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) {
      throw const UbicacionException(
        'Activa la ubicación (GPS) del teléfono y vuelve a intentarlo.',
      );
    }

    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }

    if (permiso == LocationPermission.denied) {
      throw const UbicacionException(
        'Se necesita permiso de ubicación para usar tu posición actual.',
      );
    }
    if (permiso == LocationPermission.deniedForever) {
      throw const UbicacionException(
        'El permiso de ubicación está bloqueado. Actívalo desde Ajustes > Aplicaciones > SAP Ocosingo > Permisos.',
      );
    }
    if (permiso == LocationPermission.unableToDetermine) {
      throw const UbicacionException(
        'No fue posible determinar el permiso de ubicación del teléfono.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    if (!estaDentroDeOcosingo(position.latitude, position.longitude)) {
      throw const UbicacionException(
        'Tu ubicación actual está fuera de la zona permitida de Ocosingo. Puedes marcar manualmente otro punto dentro del mapa.',
      );
    }

    try {
      return await direccionDesdePunto(position.latitude, position.longitude);
    } catch (_) {
      return UbicacionReporte(
        texto: 'Ubicación actual seleccionada en Ocosingo',
        latitud: position.latitude,
        longitud: position.longitude,
      );
    }
  }

  bool estaDentroDeOcosingo(double latitud, double longitud) {
    const radioTierraKm = 6371.0;
    final lat1 = _rad(ConfiguracionApp.ocosingoLatitud);
    final lon1 = _rad(ConfiguracionApp.ocosingoLongitud);
    final lat2 = _rad(latitud);
    final lon2 = _rad(longitud);
    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return radioTierraKm * c <= ConfiguracionApp.radioOcosingoKm;
  }

  Future<bool> abrirEnMapa({
    required String texto,
    double? latitud,
    double? longitud,
  }) async {
    Uri uri;
    if (latitud != null && longitud != null) {
      uri = Uri.parse(
        'https://www.openstreetmap.org/?mlat=$latitud&mlon=$longitud#map=17/$latitud/$longitud',
      );
    } else {
      uri = Uri.https('www.openstreetmap.org', '/search', {
        'query': _completarConsulta(texto),
      });
    }
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _completarConsulta(String texto) {
    final lower = texto.toLowerCase();
    if (lower.contains('ocosingo')) return texto;
    return '$texto, Ocosingo, Chiapas, México';
  }

  double _rad(double value) => value * math.pi / 180;
}

class UbicacionException implements Exception {
  const UbicacionException(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}
