# Ubicación en reportes - versión 3.1

La pantalla **Nuevo reporte** permite tres formas de indicar la ubicación:

1. **Usar mi ubicación actual**: solicita permiso de ubicación al teléfono y marca el GPS actual si está dentro de la zona de Ocosingo.
2. **Buscar en el mapa**: escribe colonia, calle o referencia y consulta Nominatim/OpenStreetMap.
3. **Marcar manualmente**: toca directamente el mapa para registrar la casa de un familiar u otro punto dentro de Ocosingo.

La dirección escrita sigue siendo válida aunque la conversión automática del punto a texto falle. El mapa no debe impedir enviar un reporte.

Se corrigió el `User-Agent` enviado a Nominatim para usar únicamente caracteres ASCII y evitar `FormatException: Invalid HTTP header field value`.
