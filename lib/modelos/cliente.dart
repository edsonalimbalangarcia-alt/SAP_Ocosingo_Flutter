class Cliente {
  const Cliente({
    required this.idCliente,
    required this.nombre,
    required this.domicilioPrincipal,
    this.domicilioAlterno,
    required this.telefono,
    required this.fechaNacimiento,
    required this.sexo,
    this.latitud,
    this.longitud,
  });

  final int idCliente;
  final String nombre;
  final String domicilioPrincipal;
  final String? domicilioAlterno;
  final String telefono;
  final DateTime fechaNacimiento;
  final String sexo;
  final double? latitud;
  final double? longitud;

  bool get tieneUbicacion => latitud != null && longitud != null;

  Cliente copiar({
    String? nombre,
    String? domicilioPrincipal,
    String? domicilioAlterno,
    String? telefono,
    DateTime? fechaNacimiento,
    String? sexo,
    double? latitud,
    double? longitud,
    bool limpiarUbicacion = false,
    bool limpiarDomicilioAlterno = false,
  }) {
    return Cliente(
      idCliente: idCliente,
      nombre: nombre ?? this.nombre,
      domicilioPrincipal: domicilioPrincipal ?? this.domicilioPrincipal,
      domicilioAlterno: limpiarDomicilioAlterno
          ? null
          : (domicilioAlterno ?? this.domicilioAlterno),
      telefono: telefono ?? this.telefono,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      sexo: sexo ?? this.sexo,
      latitud: limpiarUbicacion ? null : (latitud ?? this.latitud),
      longitud: limpiarUbicacion ? null : (longitud ?? this.longitud),
    );
  }

  factory Cliente.fromJson(Map<String, dynamic> json) => Cliente(
    idCliente: int.parse(json['id_cli'].toString()),
    nombre: json['nom_cli'].toString(),
    domicilioPrincipal: json['dom_cli_1'].toString(),
    domicilioAlterno: _textoOpcional(json['dom_cli_2']),
    telefono: json['tel_cli'].toString(),
    fechaNacimiento: DateTime.parse(json['fecha_nac'].toString()),
    sexo: json['sexo'].toString(),
    latitud: double.tryParse(json['latitud']?.toString() ?? ''),
    longitud: double.tryParse(json['longitud']?.toString() ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'id_cli': idCliente,
    'nom_cli': nombre,
    'dom_cli_1': domicilioPrincipal,
    'dom_cli_2': domicilioAlterno,
    'tel_cli': telefono,
    'fecha_nac': fechaNacimiento.toIso8601String().split('T').first,
    'sexo': sexo,
    'latitud': latitud,
    'longitud': longitud,
  };

  static String? _textoOpcional(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
