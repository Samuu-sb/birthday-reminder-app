import 'package:birthday_reminder_app/models/birthday_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DatabaseService {
  static const String _birthdaysBoxName = 'birthdays';
  static const String _settingsBoxName = 'settings';

  // Inicializa Hive y abre las "cajas" (boxes) para almacenar datos.
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(BirthdayAdapter());
    await Hive.openBox<Birthday>(_birthdaysBoxName);
    await Hive.openBox(_settingsBoxName);
  }

  // Devuelve la caja de cumpleaños para poder escuchar cambios en tiempo real.
  static Box<Birthday> getBirthdays() {
    return Hive.box<Birthday>(_birthdaysBoxName);
  }

  // Añade un nuevo cumpleaños a la caja.
  static Future<void> addBirthday(Birthday birthday) async {
    final box = Hive.box<Birthday>(_birthdaysBoxName);
    await box.add(birthday);
  }

  // Elimina un cumpleaños usando su clave única.
  static Future<void> deleteBirthday(int key) async {
    final box = Hive.box<Birthday>(_birthdaysBoxName);
    await box.delete(key);
  }

  // Guarda la lista de horas para las notificaciones.
  static Future<void> saveNotificationTimes(List<TimeOfDay> times) async {
    final box = Hive.box(_settingsBoxName);
    // Convertimos TimeOfDay a un formato almacenable (String 'HH:mm')
    final timesAsString = times
        .map((time) => '${time.hour}:${time.minute}')
        .toList();
    await box.put('notificationTimes', timesAsString);
  }

  // Obtiene la lista de horas guardadas.
  static List<TimeOfDay> getNotificationTimes() {
    final box = Hive.box(_settingsBoxName);
    final timesAsString = box.get(
      'notificationTimes',
      defaultValue: <String>[],
    );

    return timesAsString.map<TimeOfDay>((timeStr) {
      final parts = timeStr.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }).toList();
  }
}
