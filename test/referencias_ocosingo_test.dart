import 'package:flutter_test/flutter_test.dart';
import 'package:sap_ocosingo/servicios/referencias_ocosingo.dart';

void main() {
  group('Referencias locales de Ocosingo', () {
    test('Magisterial devuelve coordenadas sin solicitar internet', () {
      final resultados = sugerirReferenciasOcosingo('la Magisterial, Ocosingo');
      expect(resultados, isNotEmpty);
      expect(resultados.first.esReferenciaAproximada, isTrue);
      expect(resultados.first.latitud, closeTo(16.904612, 0.000001));
    });

    test('Universidad Tecnológica de la Selva con o sin tildes', () {
      final resultados = sugerirReferenciasOcosingo(
        'Universidad Tecnologica de la Selva',
      );
      expect(resultados, isNotEmpty);
      expect(resultados.first.latitud, closeTo(16.8956083, 0.000001));
    });

    test('No inventa coordenadas para domicilios desconocidos', () {
      expect(sugerirReferenciasOcosingo('calle inexistente abc 123'), isEmpty);
    });
  });
}
