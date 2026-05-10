import 'package:hive_flutter/hive_flutter.dart';
import 'package:work_sheet_maker/models/models.dart';

class WorkEntryAdapter extends TypeAdapter<WorkEntry> {
  @override
  final int typeId = 0;

  @override
  WorkEntry read(BinaryReader reader) {
    return WorkEntry(
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      particulars: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, WorkEntry obj) {
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeString(obj.particulars);
  }
}
