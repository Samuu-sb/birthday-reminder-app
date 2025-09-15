// lib/test_model.dart

import 'package:hive/hive.dart';

part 'test_model.g.dart';

@HiveType(typeId: 10)
class TestModel {
  @HiveField(0)
  String? someData;
}
