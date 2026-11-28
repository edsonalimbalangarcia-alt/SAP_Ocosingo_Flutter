# Resumen de cambios - App Cliente v2

## Se eliminó de la app móvil
- Panel de administrador.
- Alta, edición y eliminación global de clientes.
- Gestión de empleados.
- Cambio administrativo de estados.
- Eliminación administrativa de reportes/comentarios.

## Se mantuvo exclusivamente para Cliente
- Acceso y activación de cuenta.
- Perfil propio.
- Reportes propios.
- Comentarios/mensajes propios.
- Seguimiento y notificaciones.

## Archivos renombrados/reorganizados
El código propio pasó de nombres en inglés como `controllers`, `models`, `screens`, `services` y `theme` a:

- `controladores`
- `modelos`
- `vistas`
- `servicios`
- `tema`
- `configuracion`

Las pantallas usan nombres alineados con el proyecto web, por ejemplo:

- `vistas/clientes/perfil_cliente.dart`
- `vistas/clientes/editar_cliente.dart`
- `vistas/reportes/inicio_reporte.dart`
- `vistas/reportes/crear_reporte.dart`
- `vistas/reportes/detalle_reporte.dart`
- `vistas/comentarios/inicio_comentario.dart`

## Identidad visual
Se conservaron los colores oficiales usados en la página web:

- `#2C5EAD`
- `#1591DC`
- `#4BB8FA`
- `#C4E2F5`
- fondos oscuros `#0B1320`, `#121C2D`, `#0C1B3F`
- texto secundario `#5C7C9C` / `#8BA2B5`

Se mantuvieron tarjetas redondeadas, botones tipo píldora, jerarquía visual, modo claro/oscuro e iconografía Material.
