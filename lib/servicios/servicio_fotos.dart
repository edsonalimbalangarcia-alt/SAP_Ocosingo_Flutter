import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// ===== FOTOGRAFÍAS EN ALMACENAMIENTO PRIVADO =====
// Se copian a la carpeta interna para que sobrevivan al cierre de la app.
class ServicioFotos {
  const ServicioFotos();

  static const int maximoFotos = 4;

  Future<List<String>> guardar(List<XFile> seleccionadas) async {
    if (seleccionadas.isEmpty || seleccionadas.length > maximoFotos) {
      throw const FormatException('Selecciona entre 1 y 4 fotografías.');
    }

    final documentos = await getApplicationDocumentsDirectory();
    final carpeta = Directory(p.join(documentos.path, 'reportes_sap'));
    await carpeta.create(recursive: true);

    final guardadas = <String>[];
    try {
      for (var i = 0; i < seleccionadas.length; i++) {
        final origen = File(seleccionadas[i].path);
        final extensionFoto = p.extension(origen.path).toLowerCase();
        if (!['.jpg', '.jpeg', '.png', '.webp'].contains(extensionFoto)) {
          throw const FormatException('Usa fotografías JPG, PNG o WEBP.');
        }
        if (await origen.length() > 5 * 1024 * 1024) {
          throw const FormatException(
            'Cada fotografía debe pesar menos de 5 MB.',
          );
        }
        final nombre =
            '${DateTime.now().microsecondsSinceEpoch}_${i}$extensionFoto';
        final destino = p.join(carpeta.path, nombre);
        await origen.copy(destino);
        guardadas.add(destino);
      }
      return guardadas;
    } catch (_) {
      await eliminar(guardadas);
      rethrow;
    }
  }

  Future<void> eliminar(List<String> rutas) async {
    final documentos = await getApplicationDocumentsDirectory();
    final carpeta = p.normalize(p.join(documentos.path, 'reportes_sap'));

    for (final ruta in rutas) {
      // No borrar rutas externas ni archivos de otra parte del dispositivo.
      if (!p.isWithin(carpeta, p.normalize(ruta))) continue;
      try {
        final archivo = File(ruta);
        if (await archivo.exists()) await archivo.delete();
      } catch (_) {
        // Si el archivo ya no existe, no se interrumpe la sincronización.
      }
    }
  }
}
