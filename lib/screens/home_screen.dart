import 'package:birthday_reminder_app/models/birthday_model.dart';
import 'package:birthday_reminder_app/screens/settings_screen.dart';
import 'package:birthday_reminder_app/services/database_service.dart';
import 'package:birthday_reminder_app/services/notification_service.dart';
import 'package:birthday_reminder_app/utils/date_helper.dart';
import 'package:birthday_reminder_app/widgets/birthday_card.dart';
import 'package:birthday_reminder_app/widgets/month_separator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _showAddBirthdayModal(BuildContext context) {
    final nameController = TextEditingController();
    DateTime? selectedDate;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Añadir Cumpleaños',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Por favor, introduce un nombre'
                    : null,
              ),
              const SizedBox(height: 20),
              StatefulBuilder(
                builder: (BuildContext context, StateSetter modalState) {
                  return ListTile(
                    title: Text(
                      selectedDate == null
                          ? 'Seleccionar fecha'
                          : DateFormat(
                              'd \'de\' MMMM',
                              'es_ES',
                            ).format(selectedDate!),
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (pickedDate != null) {
                        modalState(() => selectedDate = pickedDate);
                      }
                    },
                  );
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate() &&
                      selectedDate != null) {
                    final newBirthday = Birthday(
                      name: nameController.text,
                      date: selectedDate!,
                    );
                    await DatabaseService.addBirthday(newBirthday);
                    await NotificationService.scheduleBirthdayNotifications(); // Re-agendar
                    Navigator.pop(context);
                  }
                },
                child: const Text('Guardar'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final formattedDate = DateFormat(
      'EEEE, d \'de\' MMMM',
      'es_ES',
    ).format(today);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Cumpleaños',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Hoy es ${formattedDate[0].toUpperCase()}${formattedDate.substring(1)}',
              style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<Box<Birthday>>(
              valueListenable: DatabaseService.getBirthdays().listenable(),
              builder: (context, box, _) {
                final birthdays = box.values.toList().cast<Birthday>();

                // Ordenar cumpleaños por la próxima fecha
                birthdays.sort((a, b) {
                  final aDaysLeft = DateHelper.calculateDaysLeft(a.date);
                  final bDaysLeft = DateHelper.calculateDaysLeft(b.date);
                  return aDaysLeft.compareTo(bDaysLeft);
                });

                if (birthdays.isEmpty) {
                  return Center(
                    child: Text(
                      'Añade tu primer cumpleaños\ncon el botón +',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                int? currentMonth;
                return ListView.builder(
                  itemCount: birthdays.length,
                  itemBuilder: (context, index) {
                    final birthday = birthdays[index];
                    final month = birthday.date.month;
                    Widget item;

                    if (month != currentMonth) {
                      currentMonth = month;
                      item = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MonthSeparator(
                            month: DateFormat.MMMM(
                              'es_ES',
                            ).format(birthday.date),
                          ),
                          _buildSlidableCard(birthday),
                        ],
                      );
                    } else {
                      item = _buildSlidableCard(birthday);
                    }
                    return item;
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBirthdayModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSlidableCard(Birthday birthday) {
    return Slidable(
      key: ValueKey(birthday.key),
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (context) async {
              await DatabaseService.deleteBirthday(birthday.key);
              await NotificationService.scheduleBirthdayNotifications();
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Eliminar',
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
      child: BirthdayCard(
        name: birthday.name,
        date: birthday.date,
        daysLeft: DateHelper.calculateDaysLeft(birthday.date),
      ),
    );
  }
}
