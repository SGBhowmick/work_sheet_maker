// diary_events.dart
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:work_sheet_maker/models/heading.dart';
import 'package:work_sheet_maker/models/models.dart';
import 'package:work_sheet_maker/models/profile.dart';
import 'package:work_sheet_maker/theme.dart';

abstract class DiaryEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadData extends DiaryEvent {}

class AddEntry extends DiaryEvent {
  final WorkEntry entry;
  AddEntry(this.entry);
}

// NEW: Add entries for a range of dates
class AddBulkEntry extends DiaryEvent {
  final DateTime start;
  final DateTime end;
  final String particulars;
  AddBulkEntry(this.start, this.end, this.particulars);
}

class EditEntry extends DiaryEvent {
  final dynamic key;
  final WorkEntry newEntry;
  EditEntry(this.key, this.newEntry);
}

class DeleteEntry extends DiaryEvent {
  final dynamic key;
  DeleteEntry(this.key);
}

class UpdateProfile extends DiaryEvent {
  final UserProfile profile;
  UpdateProfile(this.profile);
}

class UpdateTheme extends DiaryEvent {
  final ReportTheme theme;
  UpdateTheme(this.theme);
}

class UpdateAppTheme extends DiaryEvent {
  final AppThemeType type;
  UpdateAppTheme(this.type);
}

class FilterByDate extends DiaryEvent {
  final DateTimeRange? range;
  FilterByDate(this.range);
}

class UpdateSignatories extends DiaryEvent {
  final String? counterSignLabel;
  final String? counterSignDesignation;
  final String? approveLabel;
  final String? approveDesignation;

  UpdateSignatories({
    this.counterSignLabel,
    this.counterSignDesignation,
    this.approveLabel,
    this.approveDesignation,
  });
}

// NEW: Manage Quick Text Templates
class AddTemplate extends DiaryEvent {
  final String text;
  AddTemplate(this.text);
}

class DeleteTemplate extends DiaryEvent {
  final String text;
  DeleteTemplate(this.text);
}

// NEW: Update Logo Path
class UpdateLogo extends DiaryEvent {
  final String? path;
  UpdateLogo(this.path);
}

class UpdateHeaderLines extends DiaryEvent {
  final List<HeaderLine> lines;
  UpdateHeaderLines(this.lines);
}

enum FooterSection { left, right, bottom }

class UpdateFooterLines extends DiaryEvent {
  final FooterSection section;
  final List<HeaderLine> lines;
  UpdateFooterLines(this.section, this.lines);
}
