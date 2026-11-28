class Comentario {
  const Comentario({
    required this.idComentario,
    required this.mensaje,
    required this.fecha,
    this.asunto,
    this.estado,
  });

  final int idComentario;
  final String mensaje;
  final DateTime fecha;
  final String? asunto;
  final String? estado;

  factory Comentario.fromJson(Map<String, dynamic> json) => Comentario(
    idComentario: int.parse(json['id_comentario'].toString()),
    mensaje: json['mensaje'].toString(),
    fecha: DateTime.parse(json['fecha_creacion'].toString()),
    asunto: _opcional(json['asunto']),
    estado: _opcional(json['estado']),
  );

  static String? _opcional(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
