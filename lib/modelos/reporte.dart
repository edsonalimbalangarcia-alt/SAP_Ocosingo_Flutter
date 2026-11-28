class Reporte {
  const Reporte({
    required this.idReporte,
    required this.idCliente,
    required this.tipo,
    required this.descripcion,
    required this.ubicacion,
    this.referencia,
    required this.fecha,
    required this.estado,
    this.latitud,
    this.longitud,
  });

  final int idReporte;
  final int idCliente;
  final String tipo;
  final String descripcion;
  final String ubicacion;
  final String? referencia;
  final DateTime fecha;
  final String estado;
  final double? latitud;
  final double? longitud;

  bool get tienePunto => latitud != null && longitud != null;
  bool get puedeCancelar => estado.toLowerCase() == 'pendiente';

  factory Reporte.fromJson(Map<String, dynamic> json) => Reporte(
    idReporte: int.parse(json['id_rep'].toString()),
    idCliente: int.parse(json['id_cli'].toString()),
    tipo: json['tipo_rep'].toString(),
    descripcion: json['descripcion'].toString(),
    ubicacion: json['dom_rep_1'].toString(),
    referencia: _textoOpcional(json['dom_rep_2']),
    fecha: DateTime.parse(json['fecha_rep'].toString()),
    estado: json['estado'].toString(),
    latitud: _doubleOpcional(json['latitud']),
    longitud: _doubleOpcional(json['longitud']),
  );

  Map<String, dynamic> toJson() => {
    'id_cli': idCliente,
    'tipo_rep': tipo,
    'descripcion': descripcion,
    'dom_rep_1': ubicacion,
    'dom_rep_2': referencia,
    'latitud': latitud,
    'longitud': longitud,
  };

  Map<String, dynamic> toCacheJson() => {
    ...toJson(),
    'id_rep': idReporte,
    'fecha_rep': fecha.toIso8601String(),
    'estado': estado,
  };

  static double? _doubleOpcional(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    return double.tryParse(value.toString());
  }

  static String? _textoOpcional(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
