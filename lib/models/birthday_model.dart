// lib/models/birthday_model.dart

import 'package:hive/hive.dart';

// Esta línea es CRUCIAL. Le dice a Dart que este archivo tiene una "parte" generada.
part '../../models/birthday_model.g.dart';

// Esta anotación @HiveType le dice al generador que procese esta clase.
@HiveType(typeId: 0)
class Birthday extends HiveObject {
  // La anotación @HiveField es necesaria para cada campo que quieras guardar.
  @HiveField(0)
  late String name;

  @HiveField(1)
  late DateTime date;

  Birthday({required this.name, required this.date});
}
