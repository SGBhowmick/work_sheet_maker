import 'dart:convert'; // Required for JSON encoding/decoding
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/models/heading.dart';
import 'package:work_sheet_maker/models/models.dart';
import 'package:work_sheet_maker/models/profile.dart';
import 'package:work_sheet_maker/state/diary_state.dart';
import 'package:work_sheet_maker/theme.dart';

class DiaryBloc extends Bloc<DiaryEvent, DiaryState> {
  final Box<WorkEntry> entryBox;
  final Box<UserProfile> profileBox;
  final Box<ReportTheme> themeBox;
  final Box settingsBox;

  DiaryBloc(this.entryBox, this.profileBox, this.themeBox, this.settingsBox)
    : super(DiaryState(theme: ReportTheme(), isLoading: true)) {
    on<LoadData>((event, emit) {
      try {
        // 1. Load Entries
        final entries = entryBox.values.toList();
        entries.sort((a, b) => b.date.compareTo(a.date));

        // 2. Load Profile & Theme
        final profile = profileBox.get('current_user');
        final theme = themeBox.get('current_theme') ?? ReportTheme();

        // 3. Load App Theme
        final savedThemeIndex = settingsBox.get(
          'app_theme_mode_idx',
          defaultValue: AppThemeType.light.index,
        );
        final savedAppTheme =
            AppThemeType.values[savedThemeIndex is int ? savedThemeIndex : 1];

        // 4. Load Templates
        final rawTemplates = settingsBox.get(
          'templates',
          defaultValue: ["Holiday", "Office Duty", "Site Visit"],
        );
        final templates = (rawTemplates as List).cast<String>();

        // 5. Load Logo
        final logoPath = settingsBox.get('logo_path');

        // 6. Load Header Lines (UPDATED FOR SINGLE LINE)
        List<HeaderLine> loadedHeaders = [];
        final rawHeaders = settingsBox.get('header_config_v1');
        if (rawHeaders != null) {
          final List<dynamic> decoded = jsonDecode(rawHeaders);
          loadedHeaders = decoded.map((e) => HeaderLine.fromMap(e)).toList();
        } else {
          // --- UPDATED DEFAULT: SINGLE LINE ---
          loadedHeaders = [
            HeaderLine(
              text:
                  "Work Diary of [Employee Name], [Employee Dept] for the period from [Period Date]",
              fontSize: 12, // Smaller font to fit single line
              isBold: true,
              align: 'center',
            ),
          ];
        }

        // 7. Load Footer Lines
        List<HeaderLine> loadList(String key, List<HeaderLine> defaults) {
          final raw = settingsBox.get(key);
          if (raw != null) {
            return (jsonDecode(raw) as List)
                .map((e) => HeaderLine.fromMap(e))
                .toList();
          }
          return defaults;
        }

        final leftFooter = loadList('footer_left_v1', [
          HeaderLine(text: "Counter signed", fontSize: 12, align: 'left'),
          HeaderLine(
            text: "Sr. Consultant (Projects)",
            fontSize: 12,
            isBold: true,
            align: 'left',
          ),
        ]);

        final rightFooter = loadList('footer_right_v1', [
          HeaderLine(
            text: "Approved for payment",
            fontSize: 12,
            align: 'right',
          ),
          HeaderLine(
            text: "Chief Engineer (Projects)",
            fontSize: 12,
            isBold: true,
            align: 'right',
          ),
        ]);

        final bottomFooter = loadList('footer_bottom_v1', [
          HeaderLine(
            text: "[Employee Name]",
            fontSize: 14,
            isBold: true,
            align: 'right',
          ),
          HeaderLine(
            text: "Assistant LA consultant",
            fontSize: 12,
            align: 'right',
          ),
          HeaderLine(text: "[Current Date]", fontSize: 12, align: 'right'),
        ]);

        // EMIT STATE
        emit(
          state.copyWith(
            allEntries: entries,
            filteredEntries: entries,
            profile: profile,
            theme: theme,
            appTheme: savedAppTheme,
            isLoading: false,
            templates: templates,
            logoPath: logoPath,
            headerLines: loadedHeaders,
            footerLeftLines: leftFooter,
            footerRightLines: rightFooter,
            footerBottomLines: bottomFooter,
          ),
        );
      } catch (e) {
        print("Error loading data: $e");
        emit(state.copyWith(isLoading: false));
      }
    });

    on<AddEntry>((event, emit) async {
      await entryBox.add(event.entry);
      add(LoadData());
    });

    on<AddBulkEntry>((event, emit) async {
      DateTime current = event.start;
      while (current.isBefore(event.end) ||
          current.isAtSameMomentAs(event.end)) {
        final entry = WorkEntry(date: current, particulars: event.particulars);
        await entryBox.add(entry);
        current = current.add(const Duration(days: 1));
      }
      add(LoadData());
    });

    on<EditEntry>((event, emit) async {
      await entryBox.put(event.key, event.newEntry);
      add(LoadData());
    });

    on<DeleteEntry>((event, emit) async {
      await entryBox.delete(event.key);
      add(LoadData());
    });

    on<UpdateProfile>((event, emit) async {
      await profileBox.put('current_user', event.profile);
      add(LoadData());
    });

    on<UpdateTheme>((event, emit) async {
      await themeBox.put('current_theme', event.theme);
      emit(state.copyWith(theme: event.theme));
    });

    on<UpdateAppTheme>((event, emit) async {
      await settingsBox.put('app_theme_mode_idx', event.type.index);
      emit(state.copyWith(appTheme: event.type));
    });

    on<FilterByDate>((event, emit) {
      final range = event.range;
      if (range == null) {
        emit(
          state.copyWith(
            filteredEntries: state.allEntries,
            selectedRange: null,
          ),
        );
      } else {
        final filtered = state.allEntries.where((e) {
          final eDate = DateTime(e.date.year, e.date.month, e.date.day);
          final start = DateTime(
            range.start.year,
            range.start.month,
            range.start.day,
          );
          final end = DateTime(range.end.year, range.end.month, range.end.day);
          return (eDate.isAtSameMomentAs(start) || eDate.isAfter(start)) &&
              (eDate.isAtSameMomentAs(end) || eDate.isBefore(end));
        }).toList();
        filtered.sort((a, b) => a.date.compareTo(b.date));
        emit(state.copyWith(filteredEntries: filtered, selectedRange: range));
      }
    });

    // --- SETTINGS HANDLERS ---
    on<UpdateSignatories>((event, emit) async {
      add(LoadData());
    });

    on<AddTemplate>((event, emit) async {
      final currentList = List<String>.from(state.templates);
      if (!currentList.contains(event.text)) {
        currentList.add(event.text);
        await settingsBox.put('templates', currentList);
        emit(state.copyWith(templates: currentList));
      }
    });

    on<DeleteTemplate>((event, emit) async {
      final currentList = List<String>.from(state.templates);
      currentList.remove(event.text);
      await settingsBox.put('templates', currentList);
      emit(state.copyWith(templates: currentList));
    });

    on<UpdateLogo>((event, emit) async {
      if (event.path == null) {
        await settingsBox.delete('logo_path');
      } else {
        await settingsBox.put('logo_path', event.path);
      }
      add(LoadData());
    });

    on<UpdateHeaderLines>((event, emit) async {
      final jsonString = jsonEncode(event.lines.map((e) => e.toMap()).toList());
      await settingsBox.put('header_config_v1', jsonString);
      emit(state.copyWith(headerLines: event.lines));
    });

    on<UpdateFooterLines>((event, emit) async {
      final jsonString = jsonEncode(event.lines.map((e) => e.toMap()).toList());
      if (event.section == FooterSection.left) {
        await settingsBox.put('footer_left_v1', jsonString);
        emit(state.copyWith(footerLeftLines: event.lines));
      } else if (event.section == FooterSection.right) {
        await settingsBox.put('footer_right_v1', jsonString);
        emit(state.copyWith(footerRightLines: event.lines));
      } else {
        await settingsBox.put('footer_bottom_v1', jsonString);
        emit(state.copyWith(footerBottomLines: event.lines));
      }
    });
  }
}
