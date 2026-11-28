class UbicacionReporte {
  const UbicacionReporte({
    required this.texto,
    required this.latitud,
    required this.longitud,
    this.esReferenciaAproximada = false,
  });

  final String texto;
  final double latitud;
  final double longitud;

  // true para referencias generales, no para un domicilio verificado.
  final bool esReferenciaAproximada;
}
