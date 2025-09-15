import 'package:birthday_reminder_app/screens/home_screen.dart';
import 'package:birthday_reminder_app/services/database_service.dart';
import 'package:birthday_reminder_app/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  // Asegurarse que los bindings de Flutter están inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar servicios
  await DatabaseService.init();
  await NotificationService.init();

  // Inicializar localización para formateo de fechas en español
  await initializeDateFormatting('es_ES', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Definimos los colores aquí para usarlos en toda la app
    const primaryColor = Color(0xFF6A1B9A);
    const accentColor = Color(0xFFFDD835);
    const backgroundColor = Color(0xFFF5F5F5);
    const textColor = Color(0xFF212121);

    return MaterialApp(
      title: 'Birthday Reminder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          secondary: accentColor,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: textColor),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: textColor,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
