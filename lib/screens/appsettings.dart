import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:work_sheet_maker/bloc/diary_bloc.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/state/diary_state.dart';
import 'package:work_sheet_maker/theme.dart';

class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: BlocBuilder<DiaryBloc, DiaryState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                "Theme Appearance",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildThemeOption(
                context,
                title: "System Default",
                subtitle: "Follows your device settings",
                icon: Icons.brightness_auto,
                value: AppThemeType.system,
                groupValue: state.appTheme,
              ),
              _buildThemeOption(
                context,
                title: "Light Theme",
                subtitle: "Classic clean look",
                icon: Icons.light_mode,
                value: AppThemeType.light,
                groupValue: state.appTheme,
              ),
              _buildThemeOption(
                context,
                title: "Dark Theme",
                subtitle: "Grey dark mode",
                icon: Icons.dark_mode,
                value: AppThemeType.dark,
                groupValue: state.appTheme,
              ),
              _buildThemeOption(
                context,
                title: "True Black",
                subtitle: "Pure black for OLED screens (Saves battery)",
                icon: Icons.contrast,
                value: AppThemeType.trueBlack,
                groupValue: state.appTheme,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required AppThemeType value,
    required AppThemeType groupValue,
  }) {
    final isSelected = value == groupValue;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).dividerColor,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: RadioListTile<AppThemeType>(
        title: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).iconTheme.color,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        subtitle: Text(subtitle),
        value: value,
        groupValue: groupValue,
        onChanged: (val) {
          if (val != null) {
            context.read<DiaryBloc>().add(UpdateAppTheme(val));
          }
        },
        activeColor: Theme.of(context).colorScheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
