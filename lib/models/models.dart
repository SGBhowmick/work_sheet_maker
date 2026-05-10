import 'package:hive_flutter/hive_flutter.dart';

class WorkEntry extends HiveObject {
  final DateTime date;
  final String particulars;

  WorkEntry({required this.date, required this.particulars});
}
