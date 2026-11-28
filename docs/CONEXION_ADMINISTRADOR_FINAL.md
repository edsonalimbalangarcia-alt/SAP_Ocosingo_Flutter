# Conexión final con el sitio web administrativo

La app y la página web **no se conectan directamente entre sí**. Ambas trabajan sobre la misma base de datos `agua` mediante la API PHP.

```text
App Flutter (Cliente)
        |
        | HTTP/JSON
        v
/sapocosingo/api
        |
        v
MariaDB / MySQL: agua
        ^
        |
Sitio web PHP (Administrador)
```

## En XAMPP

La carpeta de la API debe quedar exactamente en:

```text
C:\xampp\htdocs\sapocosingo\api
```

Prueba en la PC:

```text
http://localhost/sapocosingo/api/estado.php
```

Prueba desde el Samsung conectado al mismo Wi-Fi:

```text
http://192.168.11.107/sapocosingo/api/estado.php
```

La URL que se guarda dentro de la app es solamente:

```text
http://192.168.11.107/sapocosingo/api
```

No agregues `/estado.php`.

## Base de datos

Ejecuta en HeidiSQL:

1. `database/001_integracion_app_cliente.sql`
2. Opcionalmente `database/002_cuenta_cliente_demo.sql`

Cuenta de prueba:

```text
Usuario: cliente_app
Contraseña: Cliente2026!
```

## Sincronización

- Un reporte creado en la app se inserta en la tabla `reporte`.
- El panel web lee la misma tabla, por lo que aparece al administrador.
- Cuando el administrador cambia el estado, el trigger lo registra en `historial_reporte`.
- La app sincroniza al volver al primer plano, con el botón de actualizar o al deslizar hacia abajo en Inicio.
- Los comentarios/mensajes enviados desde móvil se guardan en `comentarios` y quedan vinculados al cliente.
- El mapa es opcional: si OpenStreetMap/Nominatim no responde, el cliente puede enviar la ubicación escrita.

## Si cambia la IP de la computadora

Ejecuta `ipconfig`, busca la IPv4 del adaptador Wi-Fi y actualiza la dirección desde **Servidor** dentro de la app. No es necesario recompilar el APK.
