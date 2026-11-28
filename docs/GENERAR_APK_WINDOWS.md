# Generar el APK final en Windows

## 1. Requisito previo

Antes de compilar, este comando debe funcionar sin errores:

```powershell
flutter --version
```

En el equipo usado durante el desarrollo, Flutter está en:

```text
C:\src\flutter\bin
```

Si aparece **"Una directiva de Control de aplicaciones bloqueó este archivo"**, el problema es de Windows/Control de aplicaciones, no del código de SAP Ocosingo. Comprueba qué proceso bloquea Windows con:

```powershell
& "C:\src\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe" --version
```

También puedes consultar los últimos eventos de integridad de código:

```powershell
Get-WinEvent -FilterHashtable @{
  LogName='Microsoft-Windows-CodeIntegrity/Operational'
  StartTime=(Get-Date).AddMinutes(-15)
} | Select-Object TimeCreated, Id, Message | Format-List
```

No es necesario desactivar todo Windows Defender para compilar.

## 2. APK universal

Desde la raíz del proyecto:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter build apk --release
```

Resultado:

```text
build\app\outputs\flutter-apk\app-release.apk
```

También puedes ejecutar:

```text
scripts\generar_apk.bat
```

## 3. APK para Samsung A15 5G

```powershell
flutter build apk --release --split-per-abi
```

El archivo ARM64 es:

```text
build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

O ejecuta:

```text
scripts\generar_apk_samsung_a15.bat
```
