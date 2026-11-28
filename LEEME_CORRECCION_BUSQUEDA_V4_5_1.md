# SAP Ocosingo — v4.5.1 (corrección de referencias geográficas)

## Qué se corrige
- Photon/OpenStreetMap sigue siendo el proveedor de autocompletado para lugares indexados.
- Se agregan **dos referencias locales documentadas** para resolver búsquedas frecuentes aunque Photon no encuentre coincidencias: Colonia Magisterial y Universidad Tecnológica de la Selva (campus Ocosingo).
- Las coordenadas de esas referencias **son aproximadas**, no la dirección exacta de una casa. El usuario debe ajustar el marcador en el mapa para guardar la ubicación precisa.
- Los domicilios y reportes conservan sus coordenadas y la selección manual. No cambia el contrato de la API ni las tablas de MariaDB.
- Se conserva el ajuste de letra de v4.5 y el arreglo de compilación de notificaciones.

## Instalación segura
1. **No desinstales la app ni borres sus datos** si tiene reportes/fotografías pendientes.
2. Haz copia de tu proyecto Flutter v4.5 actual.
3. Aplica el parche (copiando los archivos bajo `lib/` y `test/` a las mismas rutas) o abre este proyecto completo.
4. Ejecuta en PowerShell desde la raíz del proyecto:
   ```powershell
   flutter pub get
   dart format lib test
   flutter analyze
   flutter test
   flutter build apk --release
   ```
5. Instala como actualización solo si mantiene el mismo identificador de aplicación y firma que la instalación anterior. Si falla, **no desinstales** hasta respaldar los pendientes.
6. En Editar perfil escribe `Magisterial` o `Universidad Tecnologica de la Selva`, selecciona la referencia, **mueve el marcador al sitio exacto** y guarda.
7. Comprueba que `Mi domicilio` en Crear reporte recupere el punto y que el reporte llegue con latitud/longitud.

## Comprobación de la base de datos
En phpMyAdmin ejecuta una consulta con esquema explícito:

```sql
SELECT TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'sapocosingo_agua'
  AND TABLE_NAME = 'clientes'
  AND COLUMN_NAME IN ('latitud', 'longitud');
```

Si aparece una sola columna, **detente**: todavía hay que comprobar si el backend admite ambas antes de guardar coordenadas. No agregues ni borres tablas a ciegas.

## Límites honestos
- Este parche **no es Google Maps**. Photon depende de la cobertura de OpenStreetMap. Solo dos lugares documentados se reconocen de forma local; otros pueden no estar indexados.
- La referencia de la colonia Magisterial usa un punto publicado por el Ayuntamiento de Ocosingo en la calle Framboyán. No representa todas las casas de la colonia.
- El campus UTSelva usa coordenadas publicadas por la propia universidad.
- No se ha ejecutado Flutter en este entorno; verifica los comandos en tu VS Code.

Fuentes:
- https://ocosingo.gob.mx/docs/transparenciaf/obras2022/faism/3Trimestre/RepFin%20DESTINO%20DEL%20GASTO%20FAISM%203ER%20TRIM%202022.pdf
- https://utselva.edu.mx/MarcoLegal/ProgramaInstitucional/Documento-Plan-UTSelva-Actual.pdf
