# SAP Ocosingo móvil — Online / offline (propuesta de integración)

## Estado real

- Código modificado en el proyecto Flutter v3.1.1.
- Backend complementario entregado en un paquete APARTE. **No se ha subido al hosting.**
- Se pasó el análisis estático de los archivos PHP con `php -l`. **El entorno de trabajo no dispone de Flutter/Dart SDK, por lo que no se ha compilado un APK ni verificado en Android ni se han ejecutado tests Dart.**
- Se desconoce si la base de datos y API desplegadas coinciden con las versiones fuente guardadas; comparar antes de sustituir archivos.

## Funciones nuevas

1. Endpoint base de la app: `https://sapocosingo.alwaysdata.net/api` (sin XAMPP).
2. SQLite local (`sqflite`) guarda reportes en cola por usuario y copia de reportes confirmados y avisos previamente descargados.
3. Primero persiste la solicitud local; después intenta enviar a `POST /api/reportes/crear.php`.
4. Si no hay red o el servidor no responde, queda *Pendiente de envío*, **sin folio oficial**. Al conectarse y estando la app abierta/al reabrirse, vuelve a intentar.
5. Cada solicitud tiene `client_request_id` (UUID v4) constante para que el servidor pueda reconocer reintentos y evitar reportes duplicados. La tabla `reporte_solicitudes` es OBLIGATORIA.
6. Los errores de validación permanentes se marcan *Requiere revisión*, sin reintentar automáticamente. La opción «Descartar copia local» elimina solo la copia **no confirmada** del teléfono.
7. Se guardan hasta tres envíos pendientes por dispositivo y se limita localmente a tres nuevos reportes al día (el límite real lo valida el backend); máximo cinco reportes activos.
8. Los avisos se descargan desde `/api/avisos/listar.php` y se pueden consultar offline; no se garantizan avisos nuevos sin internet.
9. Centro interactivo de avisos con preguntas breves educativas sobre ahorro de agua; funciona offline.
10. Seguridad: HTTPS obligatorio; el token se guarda en almacenamiento seguro y no en la base local. SQLite almacena descripciones y direcciones sin cifrado propio; para usuarios reales evaluar cifrado adicional, controles de sesión, copias y aviso de privacidad.

## Cómo abrir y compilar (Windows)

1. Descomprime el proyecto en una carpeta local, diferente de `sapocosingo` de PHP.
2. Abre esa carpeta en VS Code; debe contener `pubspec.yaml`.
3. Comprueba: `flutter doctor`.
4. Ejecuta: `flutter clean`, `flutter pub get`, `flutter analyze`, `flutter test`.
5. Con Android conectado o emulador: `flutter run`.
6. Si el servidor ya responde en línea, entra con una cuenta de cliente real de pruebas. Es necesario iniciar sesión **al menos una vez con internet** antes de usar las pantallas autenticadas offline.
7. La cola offline está diseñada para Flutter **Android/iOS**; no se admite el modo SQLite sin más configuración en Chrome/Flutter web.

## Pruebas mínimas a realizar después de desplegar la API y migrar la base

- Entrar a `https://sapocosingo.alwaysdata.net/api/estado.php`: debe devolver JSON con `success: true`, sin secretos.
- Obtener avisos con sesión de cliente autenticado y revisar que aparezcan en el Centro de avisos.
- Crear un reporte conectado, ver folio confirmado en la app y comprobarlo en la web administrativa.
- Sin internet (modo avión), crear reporte: debe aparecer *Pendiente de envío* en Mis reportes y sin folio, no en MySQL todavía.
- Cerrar y reabrir la app sin internet: el reporte continúa en SQLite.
- Restaurar internet y abrir app: debe sincronizarse una sola vez; aparecer el folio. Si se reintenta con el mismo `client_request_id`, la BD debe tener solo un registro.
- Probar límite 3 reportes/día, máximo 5 abiertos, duplicado de tipo/ubicación y hasta 5 mensajes cada 24 h / 1 cada 2 min.
- Probar dos cuentas de cliente en el mismo teléfono: no deben ver los reportes locales de otra cuenta.
- Revocar token/esperar caducidad y comprobar nuevo login sin borrar borradores offline.
- Sin internet, verificar que los avisos vistos antes se siguen mostrando, pero no aparecen avisos nuevos hasta descargar.
- Comprobar en Android con un teléfono real, permisos y restauración tras suspensión. Android no garantiza sincronización automática mientras la app está completamente cerrada.

## Advertencias

- NO subas la carpeta Flutter (`lib`, `android`, etc.) al servidor PHP. Solo el paquete separado de backend.
- NO importes una base completa encima de la actual; usa únicamente la migración incremental del paquete del servidor después de respaldo.
- NO copies archivos de conexión que sobrescriban `configuracion/privada.php` o credenciales.
- Solo el backend tiene acceso a MySQL; Flutter no incluye credenciales de BD.
- La funcionalidad no está *activada en producción* hasta actualizar API, migrar BD y hacer pruebas integradas.
