import 'package:flutter/material.dart';

import 'aplicacion.dart';
import 'controladores/controlador_app.dart';
import 'servicios/servicio_notificaciones.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServicioNotificaciones.instancia.inicializar();
  final controlador = ControladorApp();
  await controlador.inicializar();
  runApp(AplicacionSapOcosingo(controlador: controlador));
}
