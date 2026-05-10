import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:work_sheet_maker/bloc/diary_bloc.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/models/models.dart';
import 'package:work_sheet_maker/screens/widgets/editentry.dart';
import 'package:work_sheet_maker/state/diary_state.dart';

class EntryFormPage extends StatefulWidget {
  const EntryFormPage({super.key});

  @override
  State<EntryFormPage> createState() => _EntryFormPageState();
}

class _EntryFormPageState extends State<EntryFormPage>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  DateTime _date = DateTime.now();
  final _particularsCtrl = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  // --- Logic Methods ---

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final entry = WorkEntry(date: _date, particulars: _particularsCtrl.text);
      context.read<DiaryBloc>().add(AddEntry(entry));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Entry Saved Successfully"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );

      _particularsCtrl.clear();
      // Optional: Reset date to today or keep selected
    }
  }

  void _confirmDeleteEntry(BuildContext context, WorkEntry entry) {
    context.read<DiaryBloc>().add(DeleteEntry(entry.key));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Entry deleted")));
  }

  void _showBulkEntryDialog() {
    DateTimeRange? range;
    final textCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Bulk Add Entry"),
        icon: const Icon(Icons.copy_all),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Add the same description for a date range (e.g., Weekdays).",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDateRangePicker(
                  context: ctx,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (picked != null) range = picked;
              },
              icon: const Icon(Icons.date_range),
              label: const Text("Select Date Range"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: textCtrl,
              decoration: const InputDecoration(
                labelText: "Particulars",
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              if (range != null && textCtrl.text.isNotEmpty) {
                context.read<DiaryBloc>().add(
                  AddBulkEntry(range!.start, range!.end, textCtrl.text),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Bulk entries added!")),
                );
              }
            },
            child: const Text("Add All"),
          ),
        ],
      ),
    );
  }

  void _addTemplateDialog() {
    final textCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("New Quick Text"),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Short Description",
            hintText: "e.g., Holiday, Site Visit",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              if (textCtrl.text.isNotEmpty) {
                context.read<DiaryBloc>().add(AddTemplate(textCtrl.text));
                Navigator.pop(ctx);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // --- UI Components ---

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Work Log",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          FilledButton.tonalIcon(
            onPressed: _showBulkEntryDialog,
            icon: const Icon(Icons.copy_all, size: 18),
            label: const Text("Bulk Add"),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(), // Close keyboard on tap
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. INPUT SECTION CARD
              _buildInputSection(colorScheme, context),

              const SizedBox(height: 24),

              // 2. TEMPLATES SECTION
              _buildTemplatesSection(colorScheme),

              const SizedBox(height: 24),

              // 3. RECENT ENTRIES HEADER
              Row(
                children: [
                  Icon(Icons.history, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    "Recent Activity",
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 4. RECENT ENTRIES LIST
              _buildRecentList(colorScheme),

              // Add extra padding at bottom for scrolling
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _submit,
        icon: const Icon(Icons.save),
        label: const Text("Save Entry"),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
    );
  }

  Widget _buildInputSection(ColorScheme colorScheme, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Date Picker Widget
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (picked != null) setState(() => _date = picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.primary.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.calendar_month,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Selected Date",
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          DateFormat('EEEE, MMM dd, yyyy').format(_date),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Icon(Icons.edit, size: 16, color: colorScheme.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Text Input
            TextFormField(
              controller: _particularsCtrl,
              decoration: InputDecoration(
                labelText: 'Work Particulars',
                hintText: 'What did you do today?',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surfaceVariant.withOpacity(0.3),
                prefixIcon: const Icon(Icons.work_outline),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  v == null || v.isEmpty ? "Please enter details" : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplatesSection(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Quick Templates",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 10),
        BlocBuilder<DiaryBloc, DiaryState>(
          builder: (context, state) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Add New Button
                InkWell(
                  onTap: _addTemplateDialog,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: colorScheme.primary,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 16, color: colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          "Add",
                          style: TextStyle(color: colorScheme.primary),
                        ),
                      ],
                    ),
                  ),
                ),
                // Template Chips
                ...state.templates.map(
                  (t) => InputChip(
                    label: Text(t),
                    onPressed: () {
                      _particularsCtrl.text = t;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Template Applied"),
                          duration: Duration(milliseconds: 500),
                        ),
                      );
                    },
                    onDeleted: () {
                      context.read<DiaryBloc>().add(DeleteTemplate(t));
                    },
                    deleteIcon: const Icon(Icons.close, size: 16),
                    backgroundColor: colorScheme.secondaryContainer,
                    labelStyle: TextStyle(
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentList(ColorScheme colorScheme) {
    return BlocBuilder<DiaryBloc, DiaryState>(
      builder: (context, state) {
        if (state.allEntries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                "No entries found. Start by adding one above!",
                style: TextStyle(color: colorScheme.outline),
              ),
            ),
          );
        }

        final recent = state.allEntries.take(10).toList(); // Show last 10

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recent.length,
          separatorBuilder: (c, i) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final e = recent[index];
            return Dismissible(
              key: Key(e.key.toString()),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.red.shade400,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (direction) async {
                return await showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Delete Entry"),
                    content: const Text(
                      "Are you sure you want to delete this entry?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          "Delete",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
              onDismissed: (direction) => _confirmDeleteEntry(context, e),
              child: Card(
                elevation: 0,
                color: colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: colorScheme.outlineVariant.withOpacity(0.5),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('dd').format(e.date),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(e.date).toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  title: Text(
                    e.particulars,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    DateFormat('EEEE, yyyy').format(e.date),
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.secondary,
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      color: colorScheme.tertiary,
                    ),
                    onPressed: () => showEditEntryDialog(context, e),
                  ),
                  onTap: () => showEditEntryDialog(context, e),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
