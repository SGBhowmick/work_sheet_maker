import 'package:flutter/material.dart';
import 'package:work_sheet_maker/models/heading.dart';
import 'package:work_sheet_maker/models/models.dart';
import 'package:work_sheet_maker/models/profile.dart';
import 'package:work_sheet_maker/theme.dart';

class DiaryState {
  final List<WorkEntry> allEntries;
  final List<WorkEntry> filteredEntries;
  final UserProfile? profile;
  final ReportTheme theme;
  final AppThemeType appTheme;
  final DateTimeRange? selectedRange;
  final bool isLoading;

  // --- NEW: Lists for Custom Headers & Footers ---
  final List<HeaderLine> headerLines;
  final List<HeaderLine>
  footerLeftLines; // Replaces counterSignLabel/Designation
  final List<HeaderLine> footerRightLines; // Replaces approveLabel/Designation
  final List<HeaderLine> footerBottomLines; // Replaces Employee Signature

  // Other Settings
  final List<String> templates;
  final String? logoPath;

  const DiaryState({
    this.allEntries = const [],
    this.filteredEntries = const [],
    this.profile,
    required this.theme,
    this.appTheme = AppThemeType.light,
    this.selectedRange,
    this.isLoading = false,
    this.headerLines = const [],
    this.footerLeftLines = const [],
    this.footerRightLines = const [],
    this.footerBottomLines = const [],
    this.templates = const ["Holiday", "Office Duty", "Site Visit"],
    this.logoPath,
  });

  DiaryState copyWith({
    List<WorkEntry>? allEntries,
    List<WorkEntry>? filteredEntries,
    UserProfile? profile,
    ReportTheme? theme,
    AppThemeType? appTheme,
    DateTimeRange? selectedRange,
    bool? isLoading,
    List<HeaderLine>? headerLines,
    List<HeaderLine>? footerLeftLines,
    List<HeaderLine>? footerRightLines,
    List<HeaderLine>? footerBottomLines,
    List<String>? templates,
    String? logoPath,
  }) {
    return DiaryState(
      allEntries: allEntries ?? this.allEntries,
      filteredEntries: filteredEntries ?? this.filteredEntries,
      profile: profile ?? this.profile,
      theme: theme ?? this.theme,
      appTheme: appTheme ?? this.appTheme,
      selectedRange: selectedRange,
      isLoading: isLoading ?? this.isLoading,
      headerLines: headerLines ?? this.headerLines,
      footerLeftLines: footerLeftLines ?? this.footerLeftLines,
      footerRightLines: footerRightLines ?? this.footerRightLines,
      footerBottomLines: footerBottomLines ?? this.footerBottomLines,
      templates: templates ?? this.templates,
      logoPath: logoPath ?? this.logoPath,
    );
  }
}
