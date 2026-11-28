# SAP Ocosingo App Cliente 2.1

## Corrección de reportes y mapa

- El mapa de OpenStreetMap/Nominatim ahora es opcional al crear un reporte.
- El cliente puede registrar una ubicación textual aunque el servicio de mapas no esté disponible.
- Cuando el mapa sí funciona, se guardan latitud y longitud internamente.
- La API ya aceptaba coordenadas nulas, por lo que no fue necesario modificar `api/reportes/crear.php`.
- Ejemplos válidos de ubicación: `Colonia Bugambilia, Calle 12` o `Calle Unión, por el deportivo`.

Esto evita que una falla externa de OpenStreetMap/Nominatim bloquee el registro de una incidencia.
