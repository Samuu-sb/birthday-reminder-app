import 'package:birthday_reminder_app/services/database_service.dart';
import 'package:birthday_reminder_app/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<TimeOfDay> _notificationTimes = [];

  @override
  void initState() {
    super.initState();
    _loadTimes();
  }

  void _loadTimes() {
    setState(() {
      _notificationTimes = DatabaseService.getNotificationTimes();
    });
  }

  Future<void> _addNotificationTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (selectedTime != null) {
      // Evitar duplicados
      if (_notificationTimes.any(
        (time) =>
            time.hour == selectedTime.hour &&
            time.minute == selectedTime.minute,
      )) {
        return;
      }

      setState(() {
        _notificationTimes.add(selectedTime);
        _notificationTimes.sort(
          (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
        );
      });
      await DatabaseService.saveNotificationTimes(_notificationTimes);
      await NotificationService.scheduleBirthdayNotifications();
    }
  }

  Future<void> _removeNotificationTime(TimeOfDay timeToRemove) async {
    setState(() {
      _notificationTimes.remove(timeToRemove);
    });
    await DatabaseService.saveNotificationTimes(_notificationTimes);
    await NotificationService.scheduleBirthdayNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ajustes', style: GoogleFonts.poppins())),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'HORA DE LA NOTIFICACIÓN',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),
          if (_notificationTimes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Text(
                'No has añadido ninguna hora para recibir notificaciones.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.grey),
              ),
            )
          else
            ..._notificationTimes.map(
              (time) => Card(
                child: ListTile(
                  title: Text(
                    time.format(context),
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _removeNotificationTime(time),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          TextButton.icon(
            icon: const Icon(Icons.add_alert),
            label: const Text('Añadir hora'),
            onPressed: _addNotificationTime,
          ),
        ],
      ),
    );
  }
}
