# Estructura de la aplicación cliente

## Decisión de arquitectura

La app móvil ya no incluye interfaces ni operaciones de Administrador o Empleados. El administrador trabaja exclusivamente desde la página web. La aplicación móvil funciona como un cliente de la API PHP y consume la misma base MariaDB/MySQL `agua`.

## Relación con la página web

| Sitio web administrativo | Aplicación móvil |
|---|---|
| `vistas/clientes/` | `lib/vistas/clientes/` |
| `vistas/reportes/` | `lib/vistas/reportes/` |
| `vistas/comentarios/` | `lib/vistas/comentarios/` |
| `modulos/controlador.php` | `lib/controladores/controlador_app.dart` |
| `clases/*.php` | `lib/modelos/` + `lib/servicios/` |
| CSS de tema | `lib/tema/` |

## Capas

- `configuracion`: constantes globales, servidor predeterminado y zona de Ocosingo.
- `modelos`: representación de cliente, reporte, comentario, sesión, historial y ubicación.
- `servicios`: HTTP/API, almacenamiento local, notificaciones y mapas.
- `controladores`: estado global y coordinación de operaciones.
- `vistas`: pantallas organizadas por módulo funcional.
- `tema`: paleta, modo claro y modo oscuro derivados del sitio web.
- `widgets`: componentes reutilizables de SAP Ocosingo.

## Flujo de datos

```text
Cliente en Flutter
      ↓
ServicioApi
      ↓
API PHP /api
      ↓
Base de datos agua
      ↑
Sitio web administrativo
```

Un reporte creado en la aplicación se inserta directamente en `reporte`; por eso el administrador lo consulta desde su módulo web sin duplicar registros.
