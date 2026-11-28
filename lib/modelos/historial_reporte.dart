class HistorialReporte {
  const HistorialReporte({
    required this.idHistorial,
    required this.idReporte,
    this.estadoAnterior,
    required this.estadoNuevo,
    required this.fecha,
    this.origen,
  });

  final int idHistorial;
  final int idReporte;
  final String? estadoAnterior;
  final String estadoNuevo;
  final DateTime fecha;
  final String? origen;

  factory HistorialReporte.fromJson(Map<String, dynamic> json) =>
      HistorialReporte(
        idHistorial: int.parse(json['id_historial'].toString()),
        idReporte: int.parse(json['id_rep'].toString()),
        estadoAnterior: _opcional(json['estado_anterior']),
        estadoNuevo: json['estado_nuevo'].toString(),
        fecha: DateTime.parse(json['fecha_cambio'].toString()),
        origen: _opcional(json['origen']),
      );

  static String? _opcional(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
