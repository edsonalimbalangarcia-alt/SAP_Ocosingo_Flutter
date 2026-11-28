# SAP Ocosingo v4.2 — Sesión permanente y recuperación segura

Este proyecto CONTINÚA la versión Flutter v4.1. No se eliminó ninguna pantalla,
carpeta o archivo de la aplicación anterior.

## Qué cambia

- Inicio de sesión con correo electrónico **o** nombre de usuario y contraseña.
  Nunca se envía la contraseña en texto claro por correo.
- Primera autenticación con internet; a partir de allí la sesión local se conserva
  entre aperturas, cierres de la app y cortes de red.
- Tokens de renovación rotatoria en almacenamiento protegido. El servidor necesita
  el parche PHP y la migración `008_sesiones_persistentes.sql`. La renovación es
  automática mientras la sesión del servidor esté vigente. Un token de renovación
  caduca tras **90 días sin usarlo**, por seguridad. Si se revoca, aparecerá la
  opción *Renovar acceso* y no se borrarán los reportes locales.
- Mensajes dentro de la app: «Se ha perdido la conexión» y «Se ha restaurado
  la conexión» después de detectar una transición real de conectividad con la API.
- Reintento de reportes pendientes y fotografías al volver a tener conexión,
  cuando la app está abierta o se reanuda. **No se garantiza sincronización con
  la app completamente cerrada**; Android puede suspender tareas.
- Recuperación con correo verificado o teléfono registrado: en ambos casos el
  código de seis dígitos se envía al **correo verificado** de esa cuenta. El
  teléfono por sí solo NO permite restablecerla. No hay SMS sin un proveedor.
- Recuperación protegida mediante código de 10 minutos, uso único e intentos
  limitados. Cambiar la contraseña revoca otras sesiones.
- Menú hamburguesa, SQLite, mapa y fotos: se mantienen de la versión v4.1.

## IMPORTANTE: Orden de publicación

1. Respalda `/home/sapocosingo/www/` y exporta `sapocosingo_agua`.
2. Compara primero el parche PHP con lo que está actualmente publicado; la copia
   de referencia del backend era anterior a algunas modificaciones recientes.
3. Ejecuta el SQL **una sola vez** en phpMyAdmin: `database/008_sesiones_persistentes.sql`.
4. Sube **solo** los archivos PHP nuevos y modificados, respetando sus rutas.
   NO reemplaces toda la carpeta `/api` ni `/www` y NO modifiques `privada.php`.
5. Verifica que el login devuelva JSON con `token` y `refresh_token` y que
   `renovar_sesion.php` funcione. Una primera sesión nueva será necesaria tras
   instalar esta versión: el refresh token no existía en v4.1.
6. Abre el ZIP Flutter en VS Code y ejecuta los comandos de compilación.
7. Prueba los pasos de abajo con una cuenta de **prueba**.

### Comandos en PowerShell, dentro del proyecto Flutter

```powershell
flutter doctor -v
flutter clean
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

APK: `build\app\outputs\flutter-apk\app-release.apk`.
No uses XAMPP. La URL se conserva fija en `lib/configuracion/configuracion_app.dart`.

## Pruebas sugeridas

1. Iniciar sesión **una vez** con correo y contraseña, cerrar la app por completo
   y volver a abrirla sin conexión. Debe entrar en la pantalla principal.
2. Con la app abierta, activar modo avión: debe aparecer el mensaje de pérdida
   de conexión y mantenerse abierta.
3. Crear un reporte con 1–4 fotos en modo avión: verificar cola SQLite.
4. Volver a wifi o datos: debe avisar conexión recuperada y sincronizar sin
   generar folios duplicados (esto también requiere el endpoint PHP de reportes
   con `client_request_id` ya preparado).
5. Probar recuperación por correo, luego por teléfono asociado a una cuenta
   con correo verificado. Debe llegar el código al email, NO un SMS.
6. Restablecer contraseña y comprobar que tokens anteriores dejan de servir.
7. Cerrar sesión expresamente y comprobar que solicita las credenciales.

### Limitaciones

- En esta entrega no fue posible ejecutar `flutter` porque el SDK no está
  instalado en el entorno de revisión. El análisis de imports y PHP es estático.
- El estado exacto de la API en alwaysdata NO está confirmado. No sobrescribas
  endpoints PHP modificados recientemente sin comparar.
- No se implementó SMS ni recuperación de una cuenta sin acceso a su correo:
  eso requeriría servicio SMS y procedimiento de verificación de identidad.
- No desinstales v4.1 si contiene reportes o fotos aún pendientes, antes de
  confirmar que un APK v4.2 conserva los datos de la misma instalación.
