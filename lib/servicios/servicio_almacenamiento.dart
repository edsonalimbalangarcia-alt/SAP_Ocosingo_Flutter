import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../configuracion/escala_texto.dart';
import '../modelos/sesion_usuario.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ServicioAlmacenamiento {
  ServicioAlmacenamiento._();
  static final ServicioAlmacenamiento instancia = ServicioAlmacenamiento._();

  static const _claveToken = 'sap_token_cliente';
  static const _claveTema = 'sap_tema_oscuro';
  static const _claveEscalaTexto = 'sap_escala_texto';
  static const _claveSesion = 'sap_ultima_sesion_cliente';
  static const _claveRefresh = 'sap_refresh_token_cliente';

  final FlutterSecureStorage _seguro = const FlutterSecureStorage();

  Future<String?> leerToken() => _seguro.read(key: _claveToken);

  Future<void> guardarToken(String token) =>
      _seguro.write(key: _claveToken, value: token);

  Future<void> eliminarToken() => _seguro.delete(key: _claveToken);

  // ===== SESIÓN PERSISTENTE: CREDENCIALES EN ALMACENAMIENTO CIFRADO =====
  // Nunca se guarda la contraseña ni el código de recuperación.
  Future<String?> leerRefreshToken() => _seguro.read(key: _claveRefresh);

  Future<void> guardarRefreshToken(String value) =>
      _seguro.write(key: _claveRefresh, value: value);

  Future<void> eliminarRefreshToken() => _seguro.delete(key: _claveRefresh);

  Future<void> guardarSesion(SesionUsuario sesion) async {
    await _seguro.write(
      key: _claveSesion,
      value: jsonEncode({
        'id_usuario': sesion.idUsuario,
        'id_cli': sesion.idCliente,
        'username': sesion.usuario,
        'rol': sesion.rol,
      }),
    );
  }

  Future<SesionUsuario?> leerSesion() async {
    final guardada = await _seguro.read(key: _claveSesion);
    if (guardada == null) return null;
    try {
      return SesionUsuario.fromJson(
        jsonDecode(guardada) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> eliminarSesion() => _seguro.delete(key: _claveSesion);

  // ==========================================================
  // AVISOS YA NOTIFICADOS POR CUENTA
  // Evita avisos repetidos al refrescar, cerrar o reabrir Flutter.
  // No almacena contraseñas ni tokens.
  // ==========================================================
  Future<Set<int>?> leerAvisosNotificados(int idUsuario) async {
    final prefs = await SharedPreferences.getInstance();
    final clave = 'sap_avisos_notificados_$idUsuario';
    if (!prefs.containsKey(clave)) return null;
    return (prefs.getStringList(clave) ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
  }

  Future<void> guardarAvisosNotificados(
    int idUsuario,
    Set<int> identificadores,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = identificadores.toList()..sort();
    // La lista se acota para evitar crecimiento ilimitado del dispositivo.
    final recientes = ids.length > 500 ? ids.sublist(ids.length - 500) : ids;
    await prefs.setStringList(
      'sap_avisos_notificados_$idUsuario',
      recientes.map((id) => id.toString()).toList(),
    );
  }

  // ==========================================================
  // ACCESIBILIDAD: TAMAÑO DE LETRA PERSISTENTE Y SIN INTERNET
  // ==========================================================
  Future<double> leerEscalaTexto() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getDouble(_claveEscalaTexto) ?? EscalaTexto.normal;
    return EscalaTexto.ajustar(valor);
  }

  Future<void> guardarEscalaTexto(double valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_claveEscalaTexto, EscalaTexto.ajustar(valor));
  }

  Future<bool> leerTemaOscuro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_claveTema) ?? false;
  }

  Future<void> guardarTemaOscuro(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveTema, value);
  }
}
