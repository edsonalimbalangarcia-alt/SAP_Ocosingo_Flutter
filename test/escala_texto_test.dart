import 'package:flutter_test/flutter_test.dart';
import 'package:sap_ocosingo/configuracion/escala_texto.dart';

void main() {
  test('La escala tiene límites de accesibilidad', () {
    expect(EscalaTexto.ajustar(0), 0.9);
    expect(EscalaTexto.ajustar(10), 1.4);
    expect(EscalaTexto.ajustar(double.nan), 1.0);
  });

  test('Aumentar, disminuir y restablecer letra', () {
    expect(EscalaTexto.aumentar(1.0), 1.1);
    expect(EscalaTexto.disminuir(1.0), 0.9);
    expect(EscalaTexto.porcentaje(EscalaTexto.normal), '100 %');
  });
}
