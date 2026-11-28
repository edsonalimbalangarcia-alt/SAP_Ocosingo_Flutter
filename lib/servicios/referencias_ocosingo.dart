import '../modelos/ubicacion_reporte.dart';

// ==============================================================
// 01. REFERENCIAS DE OCOSINGO
// Puntos documentados, NO coordenadas de domicilios particulares.
// La persona debe ajustar el marcador en el mapa si quiere
// señalar su casa, negocio o el sitio exacto de un reporte.
//
// Fuentes (consultadas en noviembre de 2026):
// - H. Ayuntamiento de Ocosingo, FAISM 2022, tercer trimestre:
//   Colonia Magisterial, calle Framboyán (16.904612, -92.076738).
// - Universidad Tecnológica de la Selva, Programa Institucional:
//   campus central (16°53'44.19" N, 92°04'57" O).
// ==============================================================

class _ReferenciaOcosingo {
  const _ReferenciaOcosingo(this.ubicacion, this.alias);
  final UbicacionReporte ubicacion;
  final List<String> alias;
}

const _referencias = <_ReferenciaOcosingo>[
  _ReferenciaOcosingo(
    UbicacionReporte(
      texto: 'Colonia Magisterial, Ocosingo, Chiapas (referencia)',
      latitud: 16.904612,
      longitud: -92.076738,
      esReferenciaAproximada: true,
    ),
    [
      'Magisterial Ocosingo Chiapas',
      'Colonia Magisterial Ocosingo',
      'La Magisterial Ocosingo',
    ],
  ),
  _ReferenciaOcosingo(
    UbicacionReporte(
      texto: 'Universidad Tecnológica de la Selva, campus Ocosingo',
      latitud: 16.8956083,
      longitud: -92.0825,
      esReferenciaAproximada: true,
    ),
    [
      'Universidad Tecnológica de la Selva Ocosingo',
      'Universidad Tecnologica de la Selva campus Ocosingo',
      'UTSelva Ocosingo',
      'UTS Ocosingo',
    ],
  ),
];

// ==============================================================
// 02. NORMALIZACIÓN Y COINCIDENCIA
// Permite búsquedas sin tildes y frases como "la magisterial".
// ==============================================================
String _normalizar(String texto) {
  final sinAcentos = texto
      .toLowerCase()
      .replaceAll(RegExp(r'[áàâä]'), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[íìîï]'), 'i')
      .replaceAll(RegExp(r'[óòôö]'), 'o')
      .replaceAll(RegExp(r'[úùûü]'), 'u')
      .replaceAll('ñ', 'n');
  return sinAcentos
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

List<UbicacionReporte> sugerirReferenciasOcosingo(String consulta) {
  final buscado = _normalizar(consulta);
  if (buscado.length < 3) return const [];

  const palabrasVacias = {'de', 'del', 'la', 'el', 'en', 'y', 'los', 'las'};
  final palabras = buscado
      .split(' ')
      .where(
        (palabra) => palabra.length >= 2 && !palabrasVacias.contains(palabra),
      )
      .toList();
  if (palabras.isEmpty) return const [];

  return _referencias
      .where((referencia) {
        return referencia.alias.any((nombre) {
          final alias = _normalizar(nombre);
          return alias.contains(buscado) ||
              palabras.every((palabra) => alias.contains(palabra));
        });
      })
      .map((referencia) => referencia.ubicacion)
      .toList();
}
