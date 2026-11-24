import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Servicio encargado de configurar el canal de alta prioridad y de emitir
/// las notificaciones locales de confirmación de pedidos.
class NotificacionesService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String canalId = 'canal_ecomarket_pedidos';
  static const String canalNombre = 'Confirmación de Pedidos';

  static bool _inicializado = false;

  /// Inicializa el plugin, crea el canal Android y solicita el permiso
  /// POST_NOTIFICATIONS en tiempo de ejecución (API 33+).
  static Future<void> inicializar() async {
    if (_inicializado) return;

    const ajustesAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ajustesIniciales = InitializationSettings(android: ajustesAndroid);

    await _plugin.initialize(settings: ajustesIniciales);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        canalId,
        canalNombre,
        description: 'Confirmación de pedidos y compras realizadas en la tienda',
        importance: Importance.max,
      ),
    );

    // En Android 13+ la notificación se bloquea silenciosamente si el usuario
    // no concede este permiso, por eso se pide al arrancar la aplicación.
    await android?.requestNotificationsPermission();

    _inicializado = true;
  }

  /// Muestra un banner Heads-up con el total pagado por la compra.
  static Future<void> mostrarNotificacionCompra(double totalPagado) async {
    final detallesAndroid = AndroidNotificationDetails(
      canalId,
      canalNombre,
      channelDescription:
          'Confirmación de pedidos y compras realizadas en la tienda',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      ticker: 'Pedido confirmado',
    );

    final detalles = NotificationDetails(android: detallesAndroid);
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000 % 2147483647;

    await _plugin.show(
      id: id,
      title: 'Pedido confirmado',
      body: 'Tu compra por \$${totalPagado.toStringAsFixed(2)} fue confirmada.',
      notificationDetails: detalles,
    );
  }
}
