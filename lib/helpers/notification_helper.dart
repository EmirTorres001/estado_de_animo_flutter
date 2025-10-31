import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: iOS);

    await _notifications.initialize(settings);
  }

  static Future<void> scheduleNotification() async {
    // Para la demostración, programamos una notificación en 30 segundos.
    // Para 18 horas, usarías: Duration(hours: 18)
    await _notifications.cancelAll(); // Cancela notificaciones anteriores

    await _notifications.show(
      0,
      '¿Cómo te sientes hoy?',
      'No olvides registrar tu estado de ánimo. ¡Es importante para tu seguimiento!',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'mood_channel',
          'Recordatorios de ánimo',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
