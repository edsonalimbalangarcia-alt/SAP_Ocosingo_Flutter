class ConfiguracionApp {
  const ConfiguracionApp._();

  static const String nombreApp = 'SAP Ocosingo';
  static const String subtituloApp = 'Servicio de agua potable';

  /// API en producción. La aplicación móvil nunca habla con MySQL directamente.
  static const String apiPredeterminada =
      'https://sapocosingo.alwaysdata.net/api';

  static const Duration tiempoEspera = Duration(seconds: 18);

  // Centro aproximado del área urbana de Ocosingo, Chiapas.
  static const double ocosingoLatitud = 16.90634;
  static const double ocosingoLongitud = -92.09349;

  /// Radio operativo para validar ubicaciones. Se usa internamente; la app no
  /// muestra coordenadas al cliente.
  static const double radioOcosingoKm = 15.0;

  // Límites de búsqueda de Photon (oeste, norte, este, sur).
  static const double limiteOeste = -92.245;
  static const double limiteNorte = 17.045;
  static const double limiteEste = -91.940;
  static const double limiteSur = 16.770;

  static const String agenteNominatim =
      'SAP-Ocosingo-App/3.1 (mx.edu.utselva.sapocosingo; academic-project)';
}
