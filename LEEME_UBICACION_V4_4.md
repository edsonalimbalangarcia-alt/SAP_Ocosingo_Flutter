# SAP Ocosingo v4.4 — Búsqueda y guardado del domicilio

## Qué cambia
- Búsqueda de colonias/calles **mientras se escribe** (Photon, con espera de 850 ms y caché).
- Sugerencias para elegir una ubicación con coordenadas, limitada al área de Ocosingo.
- Botón Buscar para una consulta explícita si no aparece una sugerencia.
- Si la calle no está catalogada, tocar manualmente el mapa y escribir la referencia, conservando el punto.
- En **Editar mis datos**, guardar domicilio, referencia, latitud y longitud en `clientes`.
- En **Crear reporte**, `Mi domicilio` reutiliza coordenadas guardadas. Reportes offline conservan el punto en SQLite.
- Se mantienen reportes, evidencias, avisos, sesiones y los módulos existentes.

## IMPORTANTE: orden de instalación
1. Respaldar el archivo PHP `www/api/clientes/perfil.php` de alwaysdata y la tabla `clientes`.
2. En phpMyAdmin verificar que existan las columnas `clientes.latitud` y `clientes.longitud`, con el SQL incluido en el parche.
3. Si faltan ambas, aplicar el ALTER TABLE del archivo opcional, tras el respaldo. Si falta solo una, agregar únicamente esa columna.
4. Comparar y subir SOLO `api/clientes/perfil.php` a `/home/sapocosingo/www/api/clientes/`. No borrar www ni reemplazar `_base.php` corregido.
5. Descomprimir el proyecto Flutter completo en otra carpeta de Windows (no sobreescribir a ciegas la que tiene datos).
6. Ejecutar `flutter pub get`, `dart format lib test`, `flutter analyze`, `flutter test`, `flutter build apk --release`.
7. Instalar como ACTUALIZACIÓN con la misma firma e ID de Android. No desinstalar si hay pendientes en SQLite.

## Prueba
1. En el teléfono, Perfil -> Editar mis datos -> escribe `Magisterial` o una calle.
2. Elige una sugerencia *si existe*, o marca manualmente un punto sobre el mapa.
3. Guarda los datos y vuelve a abrir el perfil; las coordenadas deben seguir allí.
4. Crear reporte -> Mi domicilio: el marcador debe centrarse en el punto guardado.
5. Guarda un reporte de prueba; la web debe recibir latitud/longitud y dirección.

## Límites
- Photon usa datos de OpenStreetMap y no garantiza tener todas las calles o colonias. No es Google Maps ni tiene sus resultados comerciales.
- El autocompletado necesita red. Sin conexión puedes escribir la dirección y marcar un punto si hay mapa visible en caché. Si no hay mosaicos, queda la dirección textual.
- La instancia pública de Photon es para uso razonable/experimental; para despliegue masivo utilizar proveedor propio o contratado.
- Este archivo es código revisado, no un APK probado en tu teléfono; compila y comprueba localmente.
