class SesionUsuario {
  const SesionUsuario({
    required this.idUsuario,
    required this.usuario,
    required this.rol,
    required this.idCliente,
  });

  final int idUsuario;
  final String usuario;
  final String rol;
  final int idCliente;

  factory SesionUsuario.fromJson(Map<String, dynamic> json) {
    final idCliente = int.tryParse(json['id_cli']?.toString() ?? '');
    if (idCliente == null) {
      throw const FormatException(
        'La cuenta no está vinculada con un cliente.',
      );
    }
    return SesionUsuario(
      idUsuario: int.parse(json['id_usuario'].toString()),
      usuario: json['username'].toString(),
      rol: json['rol'].toString(),
      idCliente: idCliente,
    );
  }
}
