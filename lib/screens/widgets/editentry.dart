import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:work_sheet_maker/bloc/diary_bloc.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/models/models.dart';

void showEditEntryDialog(BuildContext context, WorkEntry entry) {
  // Use ValueNotifier to update date UI without rebuilding the whole dialog
  final dateCtrl = ValueNotifier<DateTime>(entry.date);
  final particularsCtrl = TextEditingController(text: entry.particulars);

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Edit Entry"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Date Picker Section
            ValueListenableBuilder<DateTime>(
              valueListenable: dateCtrl,
              builder: (context, date, _) {
                return InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) dateCtrl.value = picked;
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: "Date",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormat('dd-MM-yyyy').format(date)),
                        const Icon(Icons.calendar_month, size: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Particulars Text Field
            TextField(
              controller: particularsCtrl,
              decoration: const InputDecoration(
                labelText: 'Particulars',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Cancel"),
        ),
        FilledButton(
          onPressed: () {
            if (particularsCtrl.text.isNotEmpty) {
              // 1. Create updated entry object
              final newEntry = WorkEntry(
                date: dateCtrl.value,
                particulars: particularsCtrl.text,
              );

              // 2. Trigger Bloc Event using the Hive Key
              // Note: We use 'context' from the parent function to find the Bloc
              context.read<DiaryBloc>().add(EditEntry(entry.key, newEntry));

              // 3. Close Dialog
              Navigator.pop(ctx);

              // 4. Show Feedback
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Entry Updated")));
            }
          },
          child: const Text("Save Changes"),
        ),
      ],
    ),
  );
}
