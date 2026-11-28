import 'package:flutter/material.dart';

import '../../widgets/widgets_sap.dart';

class Ayuda extends StatelessWidget {
  const Ayuda({super.key});

  @override
  Widget build(BuildContext context) {
    const preguntas = <(String, String)>[
      (
        '¿Cómo creo un reporte?',
        'En la barra inferior selecciona “Nuevo”, describe la incidencia, escribe una ubicación dentro de Ocosingo y envía el reporte.',
      ),
      (
        '¿Cómo sé si ya están atendiendo mi reporte?',
        'En “Reportes” verás el estado actual. Al actualizar la app también recibirás una notificación cuando el administrador cambie el estado.',
      ),
      (
        '¿Puedo cancelar un reporte?',
        'Sí, mientras permanezca en estado Pendiente. Abre el detalle del reporte y utiliza “Cancelar reporte pendiente”.',
      ),
      (
        '¿Por qué el mapa no encuentra mi dirección?',
        'Escribe primero la colonia y después la calle o una referencia conocida. Si el mapa no está disponible, puedes enviar el reporte con la ubicación escrita; el mapa es una ayuda opcional.',
      ),
      (
        '¿Cómo cambio mi domicilio o teléfono?',
        'En “Perfil” selecciona “Editar contacto”. Los cambios se guardan en la misma base de datos que usa el administrador.',
      ),
      (
        '¿Cómo envío una duda o sugerencia?',
        'En “Mensajes” selecciona un asunto, escribe tu mensaje y envíalo. El administrador podrá verlo desde el módulo de comentarios del sitio web.',
      ),
      (
        '¿Qué pasa si me quedo sin internet?',
        'El reporte se guarda en este teléfono como pendiente de envío. Se intentará sincronizar cuando regrese la conexión y abras la app. Los avisos guardados anteriormente siguen disponibles.',
      ),
      (
        '¿Cuántos reportes puedo enviar?',
        'Hasta tres por día por cliente y cinco incidencias activas. Para evitar duplicados, antes de crear otro consulta el reporte existente.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Centro de ayuda')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const EncabezadoSeccion(
            'Preguntas frecuentes',
            subtitulo: 'Guía rápida para utilizar las principales funciones de la aplicación.',
            icono: Icons.help_outline_rounded,
          ),
          const SizedBox(height: 16),
          ...preguntas.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ExpansionTile(
                  title: Text(
                    p.$1,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(p.$2, style: const TextStyle(height: 1.45))],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
