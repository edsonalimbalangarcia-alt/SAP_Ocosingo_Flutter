import 'package:flutter/material.dart';

import '../../configuracion/escala_texto.dart';
import '../../controladores/controlador_app.dart';

// =============================================================
// PANTALLA DE ACCESIBILIDAD: TAMAÑO DE LETRA
// Disponible con sesión, sin sesión y sin conexión a internet.
// =============================================================
class AjustesAccesibilidad extends StatelessWidget {
  const AjustesAccesibilidad({super.key, required this.controlador});

  final ControladorApp controlador;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controlador,
      builder: (context, _) {
        final escala = controlador.escalaTexto;
        final porcentaje = EscalaTexto.porcentaje(escala);

        return Scaffold(
          appBar: AppBar(title: const Text('Tamaño de letra')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // =====================================================
              // DESCRIPCIÓN Y ESTADO ACTUAL
              // =====================================================
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personaliza la lectura',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Aumenta o disminuye el texto de SAP Ocosingo '
                        'sin cambiar la configuración del teléfono.',
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          porcentaje,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // =====================================================
              // CONTROLES: DISMINUIR, DESLIZAR, AUMENTAR Y RESTABLECER
              // =====================================================
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ajustar tamaño',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Disminuir letra',
                            onPressed: escala <= EscalaTexto.minimo
                                ? null
                                : controlador.disminuirLetra,
                            icon: const Icon(Icons.text_decrease),
                          ),
                          Expanded(
                            child: Slider(
                              value: escala,
                              min: EscalaTexto.minimo,
                              max: EscalaTexto.maximo,
                              divisions: 5,
                              label: porcentaje,
                              onChanged: controlador.establecerEscalaTexto,
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Aumentar letra',
                            onPressed: escala >= EscalaTexto.maximo
                                ? null
                                : controlador.aumentarLetra,
                            icon: const Icon(Icons.text_increase),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: escala == EscalaTexto.normal
                              ? null
                              : controlador.restablecerLetra,
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Restablecer tamaño normal'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // =====================================================
              // VISTA PREVIA DE TEXTO Y MENSAJES
              // =====================================================
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vista previa',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Corte de agua: consulta los avisos y reportes '
                        'de tu colonia desde esta aplicación.',
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'La letra se ajusta también en los formularios, '
                        'menús, botones y mensajes.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'El ajuste se guarda automáticamente y seguirá '
                'funcionando cuando no tengas internet.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}
