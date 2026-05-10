import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:work_sheet_maker/bloc/diary_bloc.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/theme.dart';

class StyleEditorSheet extends StatefulWidget {
  final ReportTheme currentTheme;
  const StyleEditorSheet({super.key, required this.currentTheme});

  @override
  State<StyleEditorSheet> createState() => _StyleEditorSheetState();
}

class _StyleEditorSheetState extends State<StyleEditorSheet> {
  late double _fontSize;
  late bool _isBold;
  late int _colorValue;
  late String _fontFamily;

  final List<int> _colors = [
    0xFF000000, // Black
    0xFF2196F3, // Blue
    0xFF4CAF50, // Green
    0xFFF44336, // Red
    0xFF607D8B, // BlueGrey
    0xFF795548, // Brown
  ];

  final List<String> _fonts = [
    'Roboto',
    'Courier',
    'Times New Roman',
    'Georgia',
    'Arial',
    'Verdana',
    'Comic Sans MS',
    'Helvetica',
    'Tahoma',
    'Trebuchet MS',
    'Impact',
    'Palatino',
    'Sans Serif',
    'Serif',
    'Monospace',
  ];

  @override
  void initState() {
    super.initState();
    _fontSize = widget.currentTheme.fontSize;
    _isBold = widget.currentTheme.isBold;
    _colorValue = widget.currentTheme.colorValue;
    _fontFamily = widget.currentTheme.fontFamily;
  }

  void _update() {
    final newTheme = ReportTheme(
      fontSize: _fontSize,
      isBold: _isBold,
      colorValue: _colorValue,
      fontFamily: _fontFamily,
    );
    context.read<DiaryBloc>().add(UpdateTheme(newTheme));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 400,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Report Style Editor",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(),

          // Font Size Slider
          Row(
            children: [
              const Text("Size: "),
              Expanded(
                child: Slider(
                  value: _fontSize,
                  min: 10,
                  max: 30,
                  divisions: 20,
                  label: _fontSize.round().toString(),
                  onChanged: (val) {
                    setState(() => _fontSize = val);
                    _update();
                  },
                ),
              ),
              Text("${_fontSize.round()}"),
            ],
          ),

          // Font Family Dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Font Family: "),
              DropdownButton<String>(
                value: _fontFamily,
                items: _fonts
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _fontFamily = val);
                    _update();
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Bold Switch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Bold Text: "),
              Switch(
                value: _isBold,
                onChanged: (val) {
                  setState(() => _isBold = val);
                  _update();
                },
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Color Picker
          const Text("Text Color: "),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _colors.map((c) {
              return GestureDetector(
                onTap: () {
                  setState(() => _colorValue = c);
                  _update();
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(c),
                    shape: BoxShape.circle,
                    border: _colorValue == c
                        ? Border.all(width: 3, color: Colors.grey)
                        : null,
                  ),
                ),
              );
            }).toList(),
          ),

          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ),
        ],
      ),
    );
  }
}
