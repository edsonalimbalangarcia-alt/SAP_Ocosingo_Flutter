import 'package:flutter/material.dart';

import '../modelos/reporte.dart';
import '../tema/colores_app.dart';

class LogoSap extends StatelessWidget {
  const LogoSap({super.key, this.altura = 58});
  final double altura;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      oscuro ? 'assets/images/logoNocturno.png' : 'assets/images/logo.png',
      height: altura,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.water_drop_rounded,
        size: 48,
        color: ColoresApp.azulMedio,
      ),
    );
  }
}

class EncabezadoSeccion extends StatelessWidget {
  const EncabezadoSeccion(
    this.titulo, {
    super.key,
    this.subtitulo,
    this.icono,
    this.accion,
  });

  final String titulo;
  final String? subtitulo;
  final IconData? icono;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icono != null) ...[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: ColoresApp.azulMedio.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icono, color: ColoresApp.azulMedio),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (subtitulo != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitulo!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? ColoresApp.textoAtenuadoOscuro
                        : ColoresApp.textoAtenuadoClaro,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (accion != null) ...[const SizedBox(width: 10), accion!],
      ],
    );
  }
}

class TarjetaResumen extends StatelessWidget {
  const TarjetaResumen({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.icono,
    this.detalle,
  });

  final String etiqueta;
  final String valor;
  final IconData icono;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: ColoresApp.azulOscuro.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icono, color: ColoresApp.azulClaro),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etiqueta, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    valor,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: ColoresApp.azulClaro,
                    ),
                  ),
                  if (detalle != null)
                    Text(
                      detalle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado({super.key, required this.estado});
  final String estado;

  @override
  Widget build(BuildContext context) {
    final color = colorEstado(estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

Color colorEstado(String estado) {
  switch (estado.toLowerCase()) {
    case 'solucionado':
      return ColoresApp.exito;
    case 'atendido':
      return ColoresApp.azulMedio;
    case 'cancelado':
    case 'fallido':
      return ColoresApp.peligro;
    default:
      return ColoresApp.advertencia;
  }
}

class TarjetaReporte extends StatelessWidget {
  const TarjetaReporte({super.key, required this.reporte, this.alTocar});
  final Reporte reporte;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      reporte.tipo,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 10),
                  EtiquetaEstado(estado: reporte.estado),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Folio REP-${reporte.idReporte} · ${formatoFecha(reporte.fecha)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Text(
                reporte.descripcion,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: ColoresApp.azulMedio,
                    size: 19,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      reporte.ubicacion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (alTocar != null) const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.accion,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, color: ColoresApp.azulMedio, size: 42),
              const SizedBox(height: 12),
              Text(
                titulo,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                mensaje,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (accion != null) ...[const SizedBox(height: 16), accion!],
            ],
          ),
        ),
      ),
    );
  }
}

String formatoFecha(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

String formatoFechaHora(DateTime value) =>
    '${formatoFecha(value)} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

void mostrarMensaje(
  BuildContext context,
  String mensaje, {
  bool error = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(mensaje),
      backgroundColor: error ? ColoresApp.peligro : null,
    ),
  );
}

Future<bool> confirmarAccion(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String confirmar = 'Confirmar',
  bool peligro = false,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(titulo),
          content: Text(mensaje),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Volver'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: peligro
                  ? FilledButton.styleFrom(backgroundColor: ColoresApp.peligro)
                  : null,
              child: Text(confirmar),
            ),
          ],
        ),
      ) ??
      false;
}
