# SAP Ocosingo v4.5 — Tamaño de letra

## Función nueva
El cliente puede elegir el tamaño del texto del 90 % al 140 % mediante el menú hamburguesa > Tamaño de letra, o desde Mi perfil. La opción también aparece en la pantalla de inicio de sesión.

- Ajuste global mediante `MaterialApp.builder` y `MediaQuery.textScaler`.
- Respeta la preferencia del sistema en su escala de referencia.
- Preferencia local persistente con `shared_preferences`.
- Funciona sin conexión y sin alterar las sesiones guardadas.
- No requiere tablas ni cambios PHP.
- Botones para aumentar, disminuir y restablecer, con vista previa.

## Instalar el parche en el proyecto actual
1. Haz una copia de tu carpeta `SAP_Ocosingo_App_Cliente_v4_4_Ubicaciones`.
2. Extrae el ZIP del parche y copia los archivos sobre las mismas rutas de la carpeta original.
3. No borres `build`, SQLite, ni los directorios del proyecto en uso.
4. En PowerShell, dentro de la raíz que contiene `pubspec.yaml`, ejecuta:

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

Si Flutter informa errores, no instales el APK; comparte el texto del error para revisar el archivo concreto. En este entorno no se cuenta con el SDK Flutter para compilar. Los problemas de estilo previos, si aparecen, no son nuevos ni impiden necesariamente el APK.

## Verificar
1. Abre la app sin iniciar sesión, toca «Ajustar tamaño de letra».
2. Cambia a 120 %, vuelve atrás y comprueba que el login tiene letras mayores.
3. Inicia sesión, abre menú hamburguesa > Tamaño de letra y prueba 90 % y 140 %.
4. Cierra la app sin cerrar sesión, desconecta internet y abre de nuevo: el ajuste debe mantenerse.
5. Comprueba que reportes, mapas y botones no se corten en tu teléfono; los controles con textos muy largos pueden requerir ajustes específicos de diseño.

## Actualización Android
La versión en `pubspec.yaml` cambia a `4.5.0+13`. Actualiza sobre la app actual siempre que la firma y el identificador Android coincidan. No desinstales una versión que tenga reportes pendientes.

## Web
La opción de tamaño de letra NO necesita cambios en PHP ni MariaDB. Para finalizar la ubicación, confirma ambas columnas `clientes.latitud` y `clientes.longitud` y que la API `api/clientes/perfil.php` ya se actualizó desde el parche de ubicaciones v4.4.
