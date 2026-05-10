import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ReportTheme {
  final double fontSize;
  final bool isBold;
  final int colorValue;
  final String fontFamily;

  ReportTheme({
    this.fontSize = 14.0,
    this.isBold = false,
    this.colorValue = 0xFF000000,
    this.fontFamily = 'Roboto',
  });

  Color get color => Color(colorValue);
  FontWeight get fontWeight => isBold ? FontWeight.bold : FontWeight.normal;
}

class ReportThemeAdapter extends TypeAdapter<ReportTheme> {
  @override
  final int typeId = 2;

  @override
  ReportTheme read(BinaryReader reader) {
    return ReportTheme(
      fontSize: reader.readDouble(),
      isBold: reader.readBool(),
      colorValue: reader.readInt(),
      fontFamily: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, ReportTheme obj) {
    writer.writeDouble(obj.fontSize);
    writer.writeBool(obj.isBold);
    writer.writeInt(obj.colorValue);
    writer.writeString(obj.fontFamily);
  }
}

// 0=System, 1=Light, 2=Dark, 3=TrueBlack
enum AppThemeType { system, light, dark, trueBlack }
