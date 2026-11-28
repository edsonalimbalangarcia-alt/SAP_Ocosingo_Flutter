# SAP Ocosingo App Cliente v3.1.1

Corrección de compatibilidad de dependencias:

- `flutter_secure_storage`: actualizado de `^9.2.4` a `^11.2.0`.
- `geolocator`: se conserva en `^14.1.1`.
- Versión de la app: `3.1.1+7`.

## Compilar

```powershell
flutter clean
flutter pub get
flutter analyze
flutter build apk --release
```

APK:

`build\app\outputs\flutter-apk\app-release.apk`

Si estaba instalada una versión de prueba anterior, puede ser conveniente desinstalarla antes de instalar esta versión, ya que el almacenamiento seguro cambió de versión mayor.
