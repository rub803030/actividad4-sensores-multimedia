import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Servicio de notificaciones locales de alta prioridad para EcoTrack.
class NotificacionesService {
  NotificacionesService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String canalId = 'ecotrack_eventos';
  static const String canalNombre = 'Eventos de campo';
  static const String canalDescripcion =
      'Confirmaciones de envío y alertas de emergencia en ruta';

  static bool _inicializado = false;

  /// Crea el canal Android, configura el icono y pide POST_NOTIFICATIONS.
  static Future<void> inicializar() async {
    if (_inicializado) return;

    const AndroidInitializationSettings ajustesAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings ajustesIniciales =
        InitializationSettings(android: ajustesAndroid);

    await _plugin.initialize(settings: ajustesIniciales);

    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        canalId,
        canalNombre,
        description: canalDescripcion,
        importance: Importance.max,
      ),
    );

    // Android 13+ exige este permiso en tiempo de ejecución.
    await android?.requestNotificationsPermission();
    _inicializado = true;
  }

  /// Muestra un banner heads-up de alta prioridad.
  static Future<void> mostrar({
    required String titulo,
    required String cuerpo,
  }) async {
    final AndroidNotificationDetails detallesAndroid =
        AndroidNotificationDetails(
      canalId,
      canalNombre,
      channelDescription: canalDescripcion,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      ticker: titulo,
    );

    final int id = DateTime.now().millisecondsSinceEpoch ~/ 1000 % 2147483647;
    await _plugin.show(
      id: id,
      title: titulo,
      body: cuerpo,
      notificationDetails: NotificationDetails(android: detallesAndroid),
    );
  }

  static Future<void> mostrarNotificacionEnvio(String codigo) =>
      mostrar(
        titulo: 'Reporte sincronizado',
        cuerpo: 'El reporte $codigo fue enviado a la nube correctamente.',
      );

  static Future<void> mostrarNotificacionEmergencia() => mostrar(
        titulo: 'ALERTA: impacto detectado',
        cuerpo: 'Se superó el umbral de 15.0 m/s². Revisa la ruta.',
      );
}
