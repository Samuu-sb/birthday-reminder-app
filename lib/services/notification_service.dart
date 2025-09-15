import 'package:birthday_reminder_app/models/birthday_model.dart';
import 'package:birthday_reminder_app/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);
    tz.initializeTimeZones();
  }

  // Esta es la función principal que se llamará cada vez que los datos cambien.
  static Future<void> scheduleBirthdayNotifications() async {
    // 1. Cancelar todas las notificaciones pendientes para evitar duplicados.
    await _notificationsPlugin.cancelAll();

    // 2. Obtener los datos necesarios.
    final birthdays = DatabaseService.getBirthdays().values.toList();
    final notificationTimes = DatabaseService.getNotificationTimes();
    final now = DateTime.now();

    // 3. Filtrar los cumpleaños que son hoy.
    final todayBirthdays = birthdays
        .where((b) => b.date.day == now.day && b.date.month == now.month)
        .toList();

    if (todayBirthdays.isEmpty || notificationTimes.isEmpty) {
      return; // No hay nada que notificar hoy.
    }

    // 4. Crear el cuerpo de la notificación.
    String notificationBody;
    if (todayBirthdays.length == 1) {
      notificationBody =
          '¡Hoy es el cumpleaños de ${todayBirthdays.first.name}!';
    } else {
      notificationBody =
          'Hoy cumplen años: ${todayBirthdays.map((b) => b.name).join(', ')}.';
    }

    // 5. Agendar una notificación para cada hora especificada.
    for (int i = 0; i < notificationTimes.length; i++) {
      final time = notificationTimes[i];
      await _scheduleDailyNotification(
        id: i, // ID único para cada hora
        title: '🎉 Recordatorio de Cumpleaños 🎉',
        body: notificationBody,
        scheduledTime: time,
      );
    }
  }

  static Future<void> _scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay scheduledTime,
  }) async {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      scheduledTime.hour,
      scheduledTime.minute,
    );

    // Si la hora programada para hoy ya pasó, se agenda para mañana.
    // Esto es para la repetición diaria.
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'birthday_channel_id',
          'Birthday Notifications',
          channelDescription: 'Canal para recordatorios de cumpleaños.',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents:
          DateTimeComponents.time, // Repetir todos los días a esta hora
    );
  }
}
