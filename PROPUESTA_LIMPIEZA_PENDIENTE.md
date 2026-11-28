# Archivos candidatos a eliminar · Pendiente de autorización

**Ningún archivo original se ha borrado en esta entrega.**

Antes de eliminar, confirmar con el propietario de SAP Ocosingo:

1. `lib/vistas/autenticacion/configurar_servidor.dart` — La app ya no lo importa ni lo muestra; se conserva como pantalla de solo lectura por compatibilidad.
2. `ios/` — Proyecto de compilación para iPhone; no es necesario al crear un APK Android, pero es valioso si se desea usar iOS en el futuro.
3. `web/` — Plataforma Flutter Web; no es necesaria para el APK, pero no debe confundirse con la página PHP de alwaysdata.
4. `docs/` y los README históricos — Documentación de versiones anteriores. Se conserva como historial hasta autorizar compactación.

**No borrar** `android/`, `lib/`, `assets/`, `test/`, `pubspec.yaml`, el Gradle wrapper, los íconos de Android ni archivos de registro/configuración de Flutter; pueden ser necesarios para compilar.

No eliminar la base local SQLite del teléfono ni desinstalar la versión anterior sin comprobar respaldo de los reportes pendientes. Instalar un APK sobre el mismo `applicationId` puede conservar los datos, siempre que la firma de ambas versiones sea compatible.
