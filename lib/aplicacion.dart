import 'package:flutter/material.dart';

import 'controladores/controlador_app.dart';
import 'tema/tema_app.dart';
import 'vistas/autenticacion/iniciar_sesion.dart';
import 'vistas/principal/navegacion_cliente.dart';

class AplicacionSapOcosingo extends StatelessWidget {
  const AplicacionSapOcosingo({super.key, required this.controlador});

  final ControladorApp controlador;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controlador,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SAP Ocosingo',
          theme: TemaApp.claro,
          darkTheme: TemaApp.oscuro,
          themeMode: controlador.temaOscuro ? ThemeMode.dark : ThemeMode.light,
          // ==========================================================
          // ACCESIBILIDAD: AJUSTAR TEXTO EN TODA LA APLICACIÓN
          // Conservar el ajuste de letra del sistema y sumarle el
          // elegido dentro de SAP Ocosingo. No altera iconos ni mapas.
          // ==========================================================
          builder: (context, child) {
            final medios = MediaQuery.of(context);
            final escalaSistema = medios.textScaler.scale(1.0);
            final escalaCombinada = escalaSistema * controlador.escalaTexto;
            return MediaQuery(
              data: medios.copyWith(
                textScaler: TextScaler.linear(escalaCombinada),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: controlador.autenticado
              ? NavegacionCliente(controlador: controlador)
              : IniciarSesion(controlador: controlador),
        );
      },
    );
  }
}
