import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../tema/colores_app.dart';
import '../../widgets/widgets_sap.dart';

class VistaNotificaciones extends StatelessWidget {
  const VistaNotificaciones({super.key, required this.controlador});
  final ControladorApp controlador;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (controlador.notificacionesNoLeidas > 0)
            TextButton(
              onPressed: controlador.marcarTodasLeidas,
              child: const Text('Marcar leídas'),
            ),
        ],
      ),
      body: controlador.notificaciones.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: EstadoVacio(
                icono: Icons.notifications_none_rounded,
                titulo: 'Sin notificaciones',
                mensaje: 'Aquí aparecerán confirmaciones y cambios de estado de tus reportes.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: controlador.notificaciones.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final n = controlador.notificaciones[index];
                return Card(
                  child: ListTile(
                    onTap: () => controlador.marcarNotificacionLeida(n.id),
                    leading: CircleAvatar(
                      backgroundColor: ColoresApp.azulMedio.withValues(
                        alpha: .12,
                      ),
                      child: const Icon(
                        Icons.notifications_active_outlined,
                        color: ColoresApp.azulMedio,
                      ),
                    ),
                    title: Text(
                      n.titulo,
                      style: TextStyle(
                        fontWeight: n.leida ? FontWeight.w600 : FontWeight.w900,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${n.mensaje}\n${formatoFechaHora(n.fecha)}'),
                    ),
                    isThreeLine: true,
                    trailing: n.leida
                        ? null
                        : const Icon(
                            Icons.circle,
                            size: 10,
                            color: ColoresApp.azulMedio,
                          ),
                  ),
                );
              },
            ),
    );
  }
}
