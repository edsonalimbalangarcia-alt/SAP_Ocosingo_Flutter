# SAP Ocosingo · App Flutter 4.1.0

## 1. Abre el proyecto

1. Extrae el ZIP en una carpeta distinta de la web PHP. **No** copies `lib/` a `www`.
2. En VS Code selecciona **Archivo → Abrir carpeta** y elige la carpeta con `pubspec.yaml`.
3. Requisitos comprobados anteriormente en Windows: Flutter 3.47.5, Dart 3.13.4, Android SDK. Compruébalos nuevamente con `flutter doctor -v`.

## 2. Instala las dependencias y analiza

Abre una terminal PowerShell en la carpeta del proyecto:

```powershell
flutter clean
flutter pub get
dart format lib test
flutter analyze
flutter test
```

`dart format` ordena en líneas y sangrías los archivos actuales sin cambiar su comportamiento. Si `flutter analyze` o `flutter test` devuelve un error, **no continúes con la compilación**; conserva el mensaje para corregirlo.

## 3. Ejecuta en un teléfono Android

Conecta el teléfono por USB, habilita Depuración USB en Opciones de desarrollador y acepta la autorización de depuración en el dispositivo:

```powershell
flutter devices
flutter run
```

Si aparecen varios dispositivos, selecciona el teléfono Android o usa `flutter run -d ID_DEL_DISPOSITIVO`.

## 4. Genera tu APK

Después de una ejecución correcta:

```powershell
flutter build apk --release
```

Archivo generado:

`build\app\outputs\flutter-apk\app-release.apk`

Cópialo al teléfono y ábrelo desde la carpeta Descargas. El proyecto actual conserva la **firma de depuración** para una prueba académica; antes de distribuir oficialmente necesitarás una clave propia de firma.

## 5. Compatibilidad que debe comprobarse en alwaysdata

- La API base es **fija**: `https://sapocosingo.alwaysdata.net/api`.
- El login utiliza `POST api/autenticacion/iniciar_sesion.php` con `username` y `password`.
- Activación requiere: `id_cli`, `telefono`, `fecha_nac`, `username`, `correo`, `password`.
- Verificación por enlace se realiza **desde el correo**, no desde la app.
- Reportes: `POST api/reportes/crear.php` (JSON) con `client_request_id`.
- Fotos: `POST api/reportes/subir_evidencias.php` (multipart: `id_rep` y `fotos[]`). Si ese PHP no se ha publicado, **el reporte puede recibir folio pero las fotos quedarán pendientes en SQLite**. Revisa también la ubicación de `UPLOADS_DIR` en el servidor.
- El endpoint `reportes/crear.php` de producción DEBE procesar `client_request_id` y la tabla `reporte_solicitudes` para evitar duplicados cuando una petición se procesa pero el teléfono pierde la respuesta. **La existencia de la tabla SQL por sí sola no garantiza esa protección.**
- Los límites de 3 reportes por día, 5 incidencias activas y anti-spam deben verificarse **en PHP**, además de los controles de la app.

## 6. Pruebas mínimas

1. Primera instalación con internet: acceso con usuario de cliente que tenga el correo verificado.
2. Activar cuenta de padrón sin acceso: completar correo y comprobar llegada del enlace.
3. Marcar ubicación en el mapa: GPS, buscar y tocar punto; confirmar coordenadas dentro de Ocosingo.
4. Adjuntar entre 1 y 4 fotos, eliminar una miniatura y comprobar límite de selección.
5. Cortar internet y crear un reporte: estado **pendiente de envío**, persistente al reiniciar la app.
6. Restaurar internet y sincronizar: comprobar folio **REP-ID** y que aparezca exactamente una vez en el administrador.
7. Si las fotos no se envían: abrir **Estado de sincronización** y verificar que las fotos no se hayan perdido.
8. Descargar avisos con internet, desconectarse y comprobar los avisos guardados.
9. Probar modo claro/oscuro, menú hamburguesa, ayuda, comentarios y cierre de sesión.

## 7. Limitaciones de la entrega

No se pudo ejecutar `flutter analyze`, `flutter test`, `flutter run` ni compilar un APK dentro del entorno de preparación, porque el SDK de Flutter no está instalado aquí. Se hicieron verificaciones estáticas de imports, sintaxis léxica, XML y estructura del ZIP. La compatibilidad funcional con el servidor en producción debe validarse en el teléfono; su última versión publicada no está disponible como copia exacta en este paquete.

No se ha eliminado ninguna carpeta ni archivo del proyecto original. Revisa `PROPUESTA_LIMPIEZA_PENDIENTE.md` antes de autorizar cualquier eliminación.
