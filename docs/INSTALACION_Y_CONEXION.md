# Instalación y conexión con el sitio web

## 1. Preparar la base de datos

En HeidiSQL o phpMyAdmin selecciona la base `agua` y ejecuta:

`database/001_integracion_app_cliente.sql`

La migración agrega:

- relación `usuarios.id_cli`;
- tabla `api_tokens`;
- `latitud` y `longitud` internas en reportes;
- vínculo de comentarios con clientes;
- tabla `historial_reporte`;
- trigger que registra los cambios de estado realizados desde el panel web.

No elimina las tablas existentes del proyecto.

## 2. Publicar la API en XAMPP

Copia la carpeta `api` dentro de tu sitio web:

```text
C:\xampp\htdocs\sapocosingo\api
```

La dirección de prueba en la misma computadora será:

```text
http://localhost/sapocosingo/api/estado.php
```

Debe devolver un JSON indicando que el servidor está disponible.

## 3. Conectar un teléfono Samsung al XAMPP

`localhost` dentro del teléfono significa “el propio teléfono”, no la computadora.

1. Conecta computadora y Samsung a la misma Wi-Fi.
2. En Windows abre `cmd` y ejecuta `ipconfig`.
3. Localiza la dirección IPv4 de tu adaptador Wi-Fi, por ejemplo `192.168.1.50`.
4. Permite Apache en el Firewall de Windows para la red privada si fuera necesario.
5. Desde el navegador del teléfono prueba:

```text
http://192.168.1.50/sapocosingo/api/estado.php
```

6. En la app pulsa **Servidor** y escribe:

```text
http://192.168.1.50/sapocosingo/api
```

7. Pulsa **Probar** y después **Guardar**.

## 4. Crear/activar una cuenta de cliente

El administrador primero debe registrar a la persona en la tabla `clientes` desde el sitio web.

En la app el cliente puede pulsar **Activar cuenta**. La activación verifica:

- número de cliente (`id_cli`);
- teléfono registrado;
- fecha de nacimiento.

Después crea su usuario y contraseña sin conceder permisos administrativos.

## 5. Cuenta opcional de demostración

Puedes ejecutar `database/002_cuenta_cliente_demo.sql`.

- usuario: `cliente_app`
- contraseña: `Cliente2026!`
- cliente: `id_cli = 30`

Úsala solo para pruebas locales.

## 6. OpenStreetMap

No se requiere Google Cloud, tarjeta bancaria ni API key de Google. La app usa:

- OpenStreetMap para las teselas del mapa;
- Nominatim para buscar direcciones;
- una validación local por radio para impedir puntos fuera de la zona de Ocosingo.

La búsqueda se ejecuta únicamente cuando el usuario pulsa el botón, no como autocompletado continuo.

## 7. Compilar APK

```text
flutter pub get
flutter clean
flutter build apk --release
```

APK generado:

```text
build\app\outputs\flutter-apk\app-release.apk
```
