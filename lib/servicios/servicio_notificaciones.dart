import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ServicioNotificaciones {
  ServicioNotificaciones._();
  static final ServicioNotificaciones instancia = ServicioNotificaciones._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _inicializado = false;

  Future<void> inicializar() async {
    if (kIsWeb) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    try {
      await _plugin.initialize(settings: settings);
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }
      _inicializado = true;
    } catch (_) {
      _inicializado = false;
    }
  }

  Future<void> mostrar({
    required int id,
    required String titulo,
    required String mensaje,
    bool esAviso = false,
  }) async {
    if (!_inicializado || kIsWeb) return;
    // ==========================================================
    // CANALES SEPARADOS: reportes y avisos administrativos
    // ==========================================================
    final android = esAviso
        ? const AndroidNotificationDetails(
            'sap_ocosingo_avisos',
            'SAP Ocosingo - Avisos',
            channelDescription: 'Avisos publicados sobre el servicio de agua',
            importance: Importance.high,
            priority: Priority.high,
          )
        : const AndroidNotificationDetails(
            'sap_ocosingo_clientes',
            'SAP Ocosingo - Clientes',
            channelDescription:
                'Actualizaciones de reportes del servicio de agua',
            importance: Importance.high,
            priority: Priority.high,
          );
    final details = NotificationDetails(
      android: android,
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      id: id,
      title: titulo,
      body: mensaje,
      notificationDetails: details,
    );
  }
}
