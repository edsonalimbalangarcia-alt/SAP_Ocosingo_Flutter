# Icono claro para SAP Ocosingo (Android)

Este ajuste cambia **solo el icono de la aplicación instalada en Android**.
Usa el logotipo claro oficial ya incluido en el proyecto.
No modifica el tema oscuro/claro dentro de Flutter.

## Aplicar en un proyecto que ya tienes abierto en VS Code

1. Cierra cualquier ejecución de la app y haz una copia de la carpeta `android/app/src/main/res`.
2. Copia los archivos y carpetas de `android/app/src/main/res` de este ZIP a la misma ruta de tu proyecto, aceptando reemplazar `ic_launcher.png`.
3. Para facilitar la actualización en Android cambia `version: 3.1.1+7` por `version: 3.1.2+8` en `pubspec.yaml` (ya cambiado en el ZIP completo).
4. En PowerShell, desde la carpeta donde está `pubspec.yaml`, ejecuta:

```powershell
flutter clean
flutter pub get
flutter build apk --release
```

El APK se genera en `build\app\outputs\flutter-apk\app-release.apk`.
El teléfono puede guardar una copia del icono anterior en caché; si ocurre, reinicia el lanzador/telefono.
El icono cambia al **recompilar** el APK, no al editar o transferir solamente la imagen.
