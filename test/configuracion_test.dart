import 'package:flutter_test/flutter_test.dart';
import 'package:sap_ocosingo/configuracion/configuracion_app.dart';

void main() {
  test('La aplicación usa únicamente la API HTTPS de alwaysdata', () {
    expect(
      ConfiguracionApp.apiPredeterminada,
      'https://sapocosingo.alwaysdata.net/api',
    );
    expect(ConfiguracionApp.apiPredeterminada.startsWith('https://'), isTrue);
  });

  test('El centro del mapa está en la zona de Ocosingo', () {
    expect(ConfiguracionApp.ocosingoLatitud, inInclusiveRange(16, 18));
    expect(ConfiguracionApp.ocosingoLongitud, inInclusiveRange(-93, -91));
  });
}
