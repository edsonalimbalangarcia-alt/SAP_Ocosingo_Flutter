# SAP Ocosingo — Avisos permanentes + notificación local v5.6 / Flutter v4.3

## Alcance comprobado

Web: los avisos nuevos se publican inmediatamente y no caducan. Solo se dejan de mostrar cuando un administrador pulsa **Ocultar** o los elimina. La API y el servicio público filtran por `activo = 1`, sin usar `fecha_fin` ni `fecha_inicio` para ocultarlos. Los demás módulos no se modifican.

Flutter: compara los IDs de avisos descargados con IDs ya notificados por usuario, guardados en `SharedPreferences`. Mientras la aplicación **está ejecutándose y conectada** consulta avisos aproximadamente cada 60 segundos, y presenta una notificación local y otra en el centro de notificaciones para nuevos avisos. También se actualizan al reanudar conectividad o refrescar manualmente. No repite la notificación del mismo ID al reabrir la aplicación. La primera consulta después de actualizar establece una lista inicial y no notifica masivamente los avisos históricos. La caché SQLite y los reportes pendientes permanecen intactos.

**No equivale a notificaciones push con la app completamente cerrada**. Para eso se necesita Firebase Cloud Messaging (FCM), con un proyecto Firebase registrado para el identificador Android `mx.edu.utselva.sapocosingo`, la configuración de Android y una integración segura entre la web y FCM. No se incluyeron credenciales ficticias ni una función que pretenda enviar push.

## A. Instalar cambios WEB en FileZilla

1. Respalda los tres archivos actuales del servidor.
2. Revisa las diferencias del parche contra la versión publicada.
3. Sube SOLO estos archivos a `/home/sapocosingo/www/` respetando las rutas:
   - `vistas/avisos/inicioaviso.php`
   - `api/avisos/listar.php`
   - `servicios/avisos_publicos.php`
4. No sustituyas `www` entera, ni `configuracion/privada.php`, ni `api/_base.php` (que ya corrigieron para el login).
5. En SSH: `php -l /home/sapocosingo/www/vistas/avisos/inicioaviso.php` y `php -l /home/sapocosingo/www/api/avisos/listar.php`.
6. Revisa los avisos antiguos: después del cambio, cualquier aviso con `activo=1` volverá a ser visible, aunque su fecha antigua de vencimiento haya pasado. Oculta manualmente los que ya no deben mostrarse.

El archivo `SQL_OPCIONAL_AVISO_1.sql` permite poner `fecha_fin=NULL` en el aviso de prueba id 1 para que su registro sea coherente. NO hace falta ejecutarlo para que funcione la API nueva y no debe usarse para otros avisos sin revisión.

## B. Actualizar Flutter SIN borrar SQLite

1. Antes de actualizar, entra a **Estado de sincronización** y asegúrate de que no haya reportes ni fotos pendientes.
2. Abre en VS Code la carpeta completa `SAP_Ocosingo_App_Cliente_v4_3_Avisos`, no un solo archivo Dart.
3. Ejecuta en la terminal:

```powershell
flutter clean
flutter pub get
dart format lib
flutter analyze
flutter test
flutter build apk --release
```

4. El APK resultante estará en `build\app\outputs\flutter-apk\app-release.apk`.
5. Instala como actualización, SIN desinstalar la app anterior, siempre que esté firmada con la misma clave. Si Android rechaza la firma, NO desinstales mientras tengas datos pendientes.
6. Android: habilita notificaciones en Ajustes > Aplicaciones > SAP Ocosingo > Notificaciones.

## C. Prueba controlada

1. Publica la web y actualiza Flutter. Inicia sesión y abre **Avisos y cuidado del agua** una vez con internet para establecer la lista inicial.
2. SIN cerrar la aplicación, crea en la web un **aviso nuevo de prueba** (no editar uno antiguo), con un título identificable.
3. En aproximadamente 60 segundos, o al actualizar la lista, debe aparecer una notificación de SAP Ocosingo y el aviso en la app.
4. Bloquea el teléfono sin forzar el cierre y comprueba si Android sigue mostrando la notificación local recibida. Esto NO prueba push en segundo plano.
5. Cierra y abre la app: no debe repetirse esa notificación antigua.
6. Pulsa **Ocultar** en la web y refresca avisos en la app: debe desaparecer de la lista en línea. Si no hay conexión, podría permanecer en la última caché hasta poder sincronizar.
7. Publica un nuevo aviso sin establecer horarios: debe seguir visible mañana y después, hasta ocultarlo.

## D. Push con app cerrada (pendiente de proyecto Firebase)

Para que aparezca la notificación aun cuando Flutter no esté funcionando, hace falta:
- Crear o seleccionar un proyecto en Firebase Console y registrar la app Android con applicationId `mx.edu.utselva.sapocosingo`.
- Configurar FlutterFire (`flutterfire configure`) e incorporar `firebase_core` y `firebase_messaging`.
- Pedir autorización de notificaciones y registrar los tokens FCM por instalación de forma autenticada, actualizándolos al rotar y eliminándolos en logout.
- Enviar mensajes desde un backend HTTPS autorizado con **FCM HTTP v1** y cuenta de servicio guardada fuera de `www`. Nunca desde JavaScript público o una contraseña en la app.
- Probar recepción en primer plano, segundo plano y app cerrada, con internet y permiso de Android.

Referencia: https://firebase.google.com/docs/cloud-messaging/flutter/receive-messages
Referencia servidor: https://firebase.google.com/docs/cloud-messaging/send/v1-api

## Seguridad y estado de verificación

- No hay cambios a MariaDB obligatorios para los avisos sin vencimiento.
- No se borró información ni se modificaron autenticación, reportes, mapas o correo.
- Se comprobó `php -l` de los tres archivos PHP del parche.
- NO se ha compilado Flutter en este entorno (SDK ausente): usa `flutter analyze` y `flutter build apk` en tu PC para validar la integración Android.
- No se ha probado contra el servidor online ni un dispositivo físico desde aquí.
