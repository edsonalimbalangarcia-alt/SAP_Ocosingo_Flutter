import 'package:flutter/material.dart';

import '../../controladores/controlador_app.dart';
import '../../tema/colores_app.dart';
import '../../widgets/widgets_sap.dart';
import '../informacion/ayuda.dart';
import '../informacion/informacion.dart';
import '../principal/centro_avisos.dart';
import '../reportes/detalle_reporte.dart';

class InicioCliente extends StatelessWidget {
  const InicioCliente({
    super.key,
    required this.controlador,
    required this.irA,
  });

  final ControladorApp controlador;
  final ValueChanged<int> irA;

  @override
  Widget build(BuildContext context) {
    final cliente = controlador.cliente;
    final recientes = controlador.reportes.take(3).toList();

    return RefreshIndicator(
      onRefresh: () async {
        final error = await controlador.refrescarTodo();
        if (context.mounted && error != null)
          mostrarMensaje(context, error, error: true);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [ColoresApp.azulOscuro, ColoresApp.azulMedio],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: ColoresApp.azulMedio.withValues(alpha: .22),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Panel del cliente',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cliente == null
                            ? 'Bienvenido'
                            : 'Hola, ${_primerNombre(cliente.nombre)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Reporta incidencias, consulta su seguimiento y comunícate con SAP Ocosingo desde un solo lugar.',
                        style: TextStyle(color: Colors.white, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: ColoresApp.azulOscuro,
                        ),
                        onPressed: () => irA(2),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Crear reporte'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const LogoSap(altura: 92),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: Icon(
                controlador.servidorDisponible
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
              ),
              title: Text(
                controlador.servidorDisponible
                    ? 'Servidor disponible'
                    : 'Modo sin conexión',
              ),
              subtitle: Text(
                controlador.cantidadEnCola > 0
                    ? '${controlador.cantidadEnCola} reporte(s) esperando envío'
                    : controlador.servidorDisponible
                    ? 'Tus reportes se sincronizan con SAP Ocosingo.'
                    : 'Puedes crear reportes y consultar avisos guardados.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CentroAvisos(controlador: controlador),
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: const Text('Avisos y mini reto del agua'),
              subtitle: Text(
                controlador.avisos.isEmpty
                    ? 'Consulta avisos disponibles sin conexión y aprende a cuidar el agua.'
                    : '${controlador.avisos.length} aviso(s) guardado(s) en el dispositivo',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CentroAvisos(controlador: controlador),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final ancho = constraints.maxWidth;
              final columnas = ancho > 700 ? 4 : 2;
              return GridView.count(
                crossAxisCount: columnas,
                childAspectRatio: ancho > 700 ? 1.35 : 1.12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  TarjetaResumen(
                    etiqueta: 'Reportes',
                    valor: '${controlador.totalReportes}',
                    icono: Icons.receipt_long_outlined,
                  ),
                  TarjetaResumen(
                    etiqueta: 'Pendientes',
                    valor: '${controlador.pendientes}',
                    icono: Icons.schedule_rounded,
                  ),
                  TarjetaResumen(
                    etiqueta: 'En atención',
                    valor: '${controlador.atendidos}',
                    icono: Icons.engineering_outlined,
                  ),
                  TarjetaResumen(
                    etiqueta: 'Solucionados',
                    valor: '${controlador.solucionados}',
                    icono: Icons.check_circle_outline_rounded,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          const EncabezadoSeccion(
            'Acciones rápidas',
            subtitulo: 'Atajos para las funciones principales de tu cuenta.',
            icono: Icons.bolt_rounded,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _Accion(
                icono: Icons.add_circle_outline_rounded,
                texto: 'Nuevo reporte',
                alTocar: () => irA(2),
              ),
              _Accion(
                icono: Icons.manage_search_rounded,
                texto: 'Mis reportes',
                alTocar: () => irA(1),
              ),
              _Accion(
                icono: Icons.support_agent_rounded,
                texto: 'Enviar mensaje',
                alTocar: () => irA(3),
              ),
              _Accion(
                icono: Icons.help_outline_rounded,
                texto: 'Ayuda',
                alTocar: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Ayuda()),
                ),
              ),
              _Accion(
                icono: Icons.info_outline_rounded,
                texto: 'Información',
                alTocar: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Informacion()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          EncabezadoSeccion(
            'Actividad reciente',
            subtitulo: 'Tus últimos reportes registrados.',
            icono: Icons.history_rounded,
            accion: TextButton(
              onPressed: () => irA(1),
              child: const Text('Ver todos'),
            ),
          ),
          const SizedBox(height: 12),
          if (recientes.isEmpty)
            EstadoVacio(
              icono: Icons.water_drop_outlined,
              titulo: 'Aún no tienes reportes',
              mensaje: 'Cuando registres una incidencia aparecerá aquí para darle seguimiento.',
              accion: FilledButton.icon(
                onPressed: () => irA(2),
                icon: const Icon(Icons.add),
                label: const Text('Crear reporte'),
              ),
            )
          else
            ...recientes.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TarjetaReporte(
                  reporte: r,
                  alTocar: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DetalleReporte(controlador: controlador, reporte: r),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _primerNombre(String nombre) =>
      nombre.trim().split(RegExp(r'\s+')).first;
}

class _Accion extends StatelessWidget {
  const _Accion({
    required this.icono,
    required this.texto,
    required this.alTocar,
  });
  final IconData icono;
  final String texto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icono, size: 19, color: ColoresApp.azulMedio),
      label: Text(texto),
      onPressed: alTocar,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }
}
