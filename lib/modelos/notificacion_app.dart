class NotificacionApp {
  const NotificacionApp({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.fecha,
    this.leida = false,
  });

  final int id;
  final String titulo;
  final String mensaje;
  final DateTime fecha;
  final bool leida;

  NotificacionApp marcarLeida() => NotificacionApp(
    id: id,
    titulo: titulo,
    mensaje: mensaje,
    fecha: fecha,
    leida: true,
  );
}
