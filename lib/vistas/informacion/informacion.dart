import 'package:flutter/material.dart';

import '../../tema/colores_app.dart';
import '../../widgets/widgets_sap.dart';

class Informacion extends StatelessWidget {
  const Informacion({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Información')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Center(child: LogoSap(altura: 105)),
          const SizedBox(height: 14),
          Text(
            'SAP Ocosingo',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            'Sistema de atención del servicio de agua potable',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 22),
          const _Bloque(
            icono: Icons.water_drop_outlined,
            titulo: 'Propósito',
            texto: 'Facilitar la comunicación entre los usuarios y el personal administrativo mediante reportes de incidencias, seguimiento y avisos relacionados con el servicio de agua.',
          ),
          const SizedBox(height: 12),
          const _Bloque(
            icono: Icons.phone_android_outlined,
            titulo: 'Aplicación para clientes',
            texto: 'La aplicación móvil permite registrar y consultar únicamente la información del cliente autenticado. Las tareas administrativas permanecen en el sitio web.',
          ),
          const SizedBox(height: 12),
          const _Bloque(
            icono: Icons.sync_alt_rounded,
            titulo: 'Integración con el panel web',
            texto: 'Los reportes, comentarios y datos de contacto se guardan en la misma base de datos que utiliza el administrador, evitando duplicar información.',
          ),
          const SizedBox(height: 12),
          const _Bloque(
            icono: Icons.map_outlined,
            titulo: 'Ubicaciones',
            texto: 'El mapa utiliza OpenStreetMap y búsqueda de direcciones con Nominatim, sin una clave de Google Maps. Es una ayuda opcional: si no está disponible, el reporte puede registrarse con una ubicación escrita.',
          ),
          const SizedBox(height: 12),
          const _Bloque(
            icono: Icons.payments_outlined,
            titulo: 'Alcance',
            texto: 'SAP Ocosingo está orientado a atención, reportes y seguimiento operativo. No incluye pagos ni trámites financieros.',
          ),
        ],
      ),
    );
  }
}

class _Bloque extends StatelessWidget {
  const _Bloque({
    required this.icono,
    required this.titulo,
    required this.texto,
  });
  final IconData icono;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: ColoresApp.azulMedio.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icono, color: ColoresApp.azulMedio),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  Text(texto, style: const TextStyle(height: 1.45)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
