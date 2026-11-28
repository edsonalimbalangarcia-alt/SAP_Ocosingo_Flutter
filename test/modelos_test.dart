import 'package:flutter_test/flutter_test.dart';
import 'package:sap_ocosingo/modelos/reporte.dart';
import 'package:sap_ocosingo/modelos/cliente.dart';

void main() {
  test('Reporte interpreta coordenadas opcionales y estado', () {
    final reporte = Reporte.fromJson({
      'id_rep': 1,
      'id_cli': 30,
      'tipo_rep': 'Fuga de agua',
      'descripcion': 'Fuga frente a la vivienda',
      'dom_rep_1': 'Centro, Ocosingo',
      'dom_rep_2': null,
      'fecha_rep': '2026-09-24',
      'estado': 'Pendiente',
      'latitud': '16.9063400',
      'longitud': '-92.0934900',
    });

    expect(reporte.tienePunto, isTrue);
    expect(reporte.puedeCancelar, isTrue);
  });

  test('Domicilio conserva punto elegido desde la API y SQLite', () {
    final cliente = Cliente.fromJson({
      'id_cli': 3,
      'nom_cli': 'Cliente de prueba',
      'dom_cli_1': 'Magisterial, Ocosingo',
      'dom_cli_2': 'Referencia de prueba',
      'tel_cli': '9999999999',
      'fecha_nac': '2000-01-01',
      'sexo': 'M',
      'latitud': '16.9063400',
      'longitud': '-92.0934900',
    });

    expect(cliente.tieneUbicacion, isTrue);
    final restaurado = Cliente.fromJson(cliente.toJson());
    expect(restaurado.latitud, cliente.latitud);
    expect(restaurado.longitud, cliente.longitud);
    final sinPunto = restaurado.copiar(limpiarUbicacion: true);
    expect(sinPunto.tieneUbicacion, isFalse);
  });
}
