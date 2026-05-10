import 'package:hive_flutter/hive_flutter.dart';

class UserProfile {
  final String name;
  final String empId;
  final String dept;
  final String supervisor;

  UserProfile({
    required this.name,
    required this.empId,
    required this.dept,
    required this.supervisor,
  });
}

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 1;

  @override
  UserProfile read(BinaryReader reader) {
    return UserProfile(
      name: reader.readString(),
      empId: reader.readString(),
      dept: reader.readString(),
      supervisor: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer.writeString(obj.name);
    writer.writeString(obj.empId);
    writer.writeString(obj.dept);
    writer.writeString(obj.supervisor);
  }
}
