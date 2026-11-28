import 'package:flutter/material.dart';

import '../../configuracion/configuracion_app.dart';

// ===== PANTALLA ANTIGUA CONSERVADA POR COMPATIBILIDAD =====
// Ya no se abre desde la app. No permite modificar la URL del servidor.
// Candidata a eliminación tras autorización del propietario del proyecto.
class ConfigurarServidor extends StatelessWidget {
  const ConfigurarServidor({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servidor SAP Ocosingo')),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: ListTile(
          leading: Icon(Icons.https_rounded),
          title: Text('Conexión segura configurada'),
          subtitle: Text(ConfiguracionApp.apiPredeterminada),
        ),
      ),
    );
  }
}
