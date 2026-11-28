// =============================================================
// ACCESIBILIDAD: TAMAÑO DE LETRA DEL DISPOSITIVO
// Esta preferencia no forma parte de los datos del servidor.
// =============================================================
class EscalaTexto {
  const EscalaTexto._();

  static const double minimo = 0.9;
  static const double maximo = 1.4;
  static const double normal = 1.0;
  static const double paso = 0.1;

  // ===========================================================
  // LÍMITES Y PASOS: 90 %, 100 %, 110 %, 120 %, 130 % y 140 %
  // ===========================================================
  static double ajustar(double valor) {
    if (!valor.isFinite) return normal;
    final limitado = valor.clamp(minimo, maximo).toDouble();
    final escalones = ((limitado - minimo) / paso).round();
    return double.parse((minimo + escalones * paso).toStringAsFixed(1));
  }

  static double aumentar(double actual) => ajustar(actual + paso);
  static double disminuir(double actual) => ajustar(actual - paso);
  static String porcentaje(double valor) =>
      '${(ajustar(valor) * 100).round()} %';
}
