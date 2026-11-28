# Funciones implementadas

## Autenticación
- Inicio de sesión solo para rol Cliente.
- Activación de cuenta desde un cliente ya registrado.
- Token de sesión con expiración.
- Restauración de sesión al abrir la app.
- Cambio de contraseña.
- Cierre de sesión.

## Inicio
- Saludo con nombre del cliente.
- Total de reportes.
- Pendientes, en atención y solucionados.
- Accesos rápidos.
- Últimos reportes.
- Actualización mediante gesto de arrastre.

## Reportes
- Crear reporte.
- Tipos: fuga, falta de suministro, agua turbia, falla de medidor.
- Ubicación en texto.
- Buscar ubicación dentro de Ocosingo.
- Seleccionar/ajustar punto en OpenStreetMap.
- Usar domicilio principal como referencia rápida.
- Guardar punto internamente sin mostrar coordenadas.
- Listado, búsqueda y filtros.
- Detalle completo.
- Historial de cambios de estado.
- Cancelación por el cliente solo mientras esté Pendiente.
- Notificación local al detectar cambios de estado.

## Mensajes
- Asunto y mensaje.
- Se guardan en la misma tabla de comentarios que consulta el administrador.
- Historial propio del cliente.

## Perfil
- Consulta de datos.
- Actualización de teléfono y domicilios.
- Tema claro/oscuro.
- Configuración y prueba del servidor.
- Ayuda e información.

## Seguridad de permisos
La API móvil no expone endpoints para crear/eliminar empleados, listar todos los clientes, modificar reportes de terceros ni cambiar estados administrativos. Todas las consultas se filtran mediante el `id_cli` vinculado al token autenticado.
