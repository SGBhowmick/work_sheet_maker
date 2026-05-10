import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:work_sheet_maker/bloc/diary_bloc.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/models/adaptor.dart';
import 'package:work_sheet_maker/models/models.dart';
import 'package:work_sheet_maker/models/profile.dart';
import 'package:work_sheet_maker/screens/homescreen.dart';
import 'package:work_sheet_maker/state/diary_state.dart';
import 'package:work_sheet_maker/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(WorkEntryAdapter());
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(ReportThemeAdapter());

  // Open Boxes
  final entryBox = await Hive.openBox<WorkEntry>('work_entries_v4');
  final profileBox = await Hive.openBox<UserProfile>('user_profile_v4');
  final themeBox = await Hive.openBox<ReportTheme>('report_theme_v4');
  final settingsBox = await Hive.openBox('app_settings_v4');

  runApp(
    MyApp(
      entryBox: entryBox,
      profileBox: profileBox,
      themeBox: themeBox,
      settingsBox: settingsBox,
    ),
  );
}

class MyApp extends StatelessWidget {
  final Box<WorkEntry> entryBox;
  final Box<UserProfile> profileBox;
  final Box<ReportTheme> themeBox;
  final Box settingsBox;

  const MyApp({
    super.key,
    required this.entryBox,
    required this.profileBox,
    required this.themeBox,
    required this.settingsBox,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DiaryBloc(entryBox, profileBox, themeBox, settingsBox)
            ..add(LoadData()),
      child: BlocBuilder<DiaryBloc, DiaryState>(
        builder: (context, state) {
          // 1. LIGHT THEME (White Background)
          final lightTheme = ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white, // FORCE WHITE
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              background: Colors.white,
              surface: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: Colors.grey.shade50, // Slight offset for cards
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
            ),
          );

          // 2. STANDARD DARK THEME (Grey Background)
          final darkTheme = ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.dark,
            ),
            // Default dark theme uses dark grey for scaffold
          );

          // 3. TRUE BLACK THEME (OLED Friendly)
          final trueBlackTheme = ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: Colors.black, // PURE BLACK
            colorScheme: const ColorScheme.dark(
              primary: Colors.indigoAccent,
              background: Colors.black,
              surface: Colors.black,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.black,
              surfaceTintColor: Colors.transparent,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF121212), // Very dark grey for visibility
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFF333333)),
              ),
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Colors.black,
            ),
            navigationRailTheme: NavigationRailThemeData(
              backgroundColor: Colors.black,
            ),
          );

          // LOGIC TO SELECT THEME
          ThemeMode mode;

          switch (state.appTheme) {
            case AppThemeType.light:
              mode = ThemeMode.light;
              break;
            case AppThemeType.dark:
              mode = ThemeMode.dark;
              break;
            case AppThemeType.trueBlack:
              mode = ThemeMode.dark;
              break;
            case AppThemeType.system:
              mode = ThemeMode.system;

              break;
          }

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Work Diary',
            // Define both theme and darkTheme properties
            theme: lightTheme,
            darkTheme: state.appTheme == AppThemeType.trueBlack
                ? trueBlackTheme
                : darkTheme,
            themeMode: mode,
            home: const MainLayoutScreen(),
          );
        },
      ),
    );
  }
}
