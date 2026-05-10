import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:work_sheet_maker/bloc/diary_bloc.dart';
import 'package:work_sheet_maker/events/diary_events.dart';
import 'package:work_sheet_maker/models/heading.dart';
import 'package:work_sheet_maker/models/models.dart';
import 'package:work_sheet_maker/screens/widgets/bottomscreen.dart';
import 'package:work_sheet_maker/screens/widgets/editentry.dart';
import 'package:work_sheet_maker/state/diary_state.dart';
import 'package:work_sheet_maker/theme.dart';

class ReportViewPage extends StatelessWidget {
  const ReportViewPage({super.key});

  // --- 1. CONFIRM DELETE DIALOG (Function Definition) ---
  void _confirmDelete(BuildContext context, WorkEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Entry?"),
        content: Text(
          "Are you sure you want to delete the entry for ${DateFormat('dd-MM-yyyy').format(entry.date)}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              // Trigger the Delete Event in Bloc
              context.read<DiaryBloc>().add(DeleteEntry(entry.key));
              Navigator.pop(ctx);

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Entry Deleted")));
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showStyleEditor(BuildContext context, ReportTheme currentTheme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StyleEditorSheet(currentTheme: currentTheme),
    );
  }

  // --- UNIFIED LINE EDITOR ---
  void _editLine(
    BuildContext context,
    HeaderLine currentLine,
    Function(HeaderLine) onSave,
  ) {
    final textCtrl = TextEditingController(text: currentLine.text);
    double fontSize = currentLine.fontSize;
    bool isBold = currentLine.isBold;
    bool isUnderlined = currentLine.isUnderlined;
    String align = currentLine.align;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Edit Line Style"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: textCtrl,
                      decoration: const InputDecoration(
                        labelText: "Content",
                        border: OutlineInputBorder(),
                      ),
                      maxLines: null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text("Size: "),
                        Expanded(
                          child: Slider(
                            value: fontSize,
                            min: 2.0,
                            max: 40.0,
                            divisions: 76,
                            label: fontSize.toStringAsFixed(1),
                            onChanged: (val) => setState(() => fontSize = val),
                          ),
                        ),
                        Text(fontSize.toStringAsFixed(1)),
                      ],
                    ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'left',
                          icon: Icon(Icons.format_align_left),
                        ),
                        ButtonSegment(
                          value: 'center',
                          icon: Icon(Icons.format_align_center),
                        ),
                        ButtonSegment(
                          value: 'right',
                          icon: Icon(Icons.format_align_right),
                        ),
                      ],
                      selected: {align},
                      onSelectionChanged: (Set<String> newSelection) =>
                          setState(() => align = newSelection.first),
                      showSelectedIcon: false,
                    ),
                    SwitchListTile(
                      title: const Text("Bold"),
                      value: isBold,
                      onChanged: (val) => setState(() => isBold = val),
                      contentPadding: EdgeInsets.zero,
                    ),
                    SwitchListTile(
                      title: const Text("Underline"),
                      value: isUnderlined,
                      onChanged: (val) => setState(() => isUnderlined = val),
                      contentPadding: EdgeInsets.zero,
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
                    onSave(
                      HeaderLine(
                        text: textCtrl.text,
                        fontSize: fontSize,
                        isBold: isBold,
                        isUnderlined: isUnderlined,
                        align: align,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- TEXT & DATE HELPERS ---
  String _getOrdinalDate(DateTime date) {
    String suffix = 'th';
    int day = date.day;
    if (day % 10 == 1 && day != 11)
      suffix = 'st';
    else if (day % 10 == 2 && day != 12)
      suffix = 'nd';
    else if (day % 10 == 3 && day != 13)
      suffix = 'rd';
    return "${day}${suffix} ${DateFormat('MMMM').format(date)}";
  }

  String _processText(String text, DiaryState state) {
    String processed = text;
    if (processed.contains("[Employee Name]"))
      processed = processed.replaceAll(
        "[Employee Name]",
        state.profile?.name ?? "",
      );
    if (processed.contains("[Employee Dept]"))
      processed = processed.replaceAll(
        "[Employee Dept]",
        state.profile?.dept ?? "",
      );
    if (processed.contains("[Current Date]"))
      processed = processed.replaceAll(
        "[Current Date]",
        DateFormat('dd-MM-yyyy').format(DateTime.now()),
      );

    if (processed.contains("[Period Date]")) {
      if (state.selectedRange != null) {
        String start = _getOrdinalDate(state.selectedRange!.start);
        String end = _getOrdinalDate(state.selectedRange!.end);
        String year = DateFormat('yyyy').format(state.selectedRange!.end);
        processed = processed.replaceAll(
          "[Period Date]",
          "$start to $end $year",
        );
      } else {
        processed = processed.replaceAll("[Period Date]", "All History");
      }
    }
    return processed;
  }

  // --- PDF GENERATION ---
  Future<pw.Font> _resolveFont(String fontFamily, {bool isBold = false}) async {
    switch (fontFamily) {
      case 'Courier':
        return isBold
            ? await PdfGoogleFonts.courierPrimeBold()
            : await PdfGoogleFonts.courierPrimeRegular();
      case 'Times New Roman':
        return isBold
            ? await PdfGoogleFonts.crimsonTextBold()
            : await PdfGoogleFonts.crimsonTextRegular();
      case 'Roboto':
      default:
        return isBold
            ? await PdfGoogleFonts.robotoBold()
            : await PdfGoogleFonts.robotoRegular();
    }
  }

  pw.TextAlign _getPdfAlign(String align) {
    switch (align) {
      case 'left':
        return pw.TextAlign.left;
      case 'right':
        return pw.TextAlign.right;
      case 'center':
      default:
        return pw.TextAlign.center;
    }
  }

  Future<void> _generatePdf(BuildContext context, DiaryState state) async {
    final pdf = pw.Document();
    final regularFont = await _resolveFont(
      state.theme.fontFamily,
      isBold: false,
    );
    final boldFont = await _resolveFont(state.theme.fontFamily, isBold: true);

    List<pw.Widget> renderBlock(List<HeaderLine> lines) {
      return lines.map((line) {
        return pw.Container(
          width: double.infinity,
          child: pw.Text(
            _processText(line.text, state),
            textAlign: _getPdfAlign(line.align),
            style: pw.TextStyle(
              fontSize: line.fontSize,
              fontWeight: line.isBold
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
              decoration: line.isUnderlined
                  ? pw.TextDecoration.underline
                  : pw.TextDecoration.none,
            ),
          ),
        );
      }).toList();
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (pw.Context context) {
          return [
            pw.Column(children: renderBlock(state.headerLines)),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headers: ['Date', 'Particulars'],
              data: state.filteredEntries
                  .map(
                    (e) => [
                      DateFormat('dd-MM-yyyy').format(e.date),
                      e.particulars,
                    ],
                  )
                  .toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              columnWidths: {
                0: const pw.FixedColumnWidth(100),
                1: const pw.FlexColumnWidth(1),
              },
            ),
            pw.SizedBox(height: 50),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: renderBlock(state.footerLeftLines),
                  ),
                ),
                pw.SizedBox(width: 20),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: renderBlock(state.footerRightLines),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 30),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: renderBlock(state.footerBottomLines),
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'work_diary.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiaryBloc, DiaryState>(
      builder: (context, state) {
        if (state.isLoading)
          return const Center(child: CircularProgressIndicator());
        final baseStyle = TextStyle(
          fontFamily: state.theme.fontFamily,
          fontSize: state.theme.fontSize,
          color: state.theme.color,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text("Generated Diary"),
            actions: [
              IconButton(
                icon: const Icon(Icons.picture_as_pdf),
                onPressed: () => _generatePdf(context, state),
              ),
              IconButton(
                icon: const Icon(Icons.tune),
                onPressed: () => _showStyleEditor(context, state.theme),
              ),
              IconButton(
                icon: const Icon(Icons.date_range),
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (context.mounted)
                    context.read<DiaryBloc>().add(FilterByDate(picked));
                },
              ),
              if (state.selectedRange != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () =>
                      context.read<DiaryBloc>().add(FilterByDate(null)),
                ),
            ],
          ),
          body: Container(
            color: Colors.white,
            height: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionList(
                    context,
                    state.headerLines,
                    (updated) => context.read<DiaryBloc>().add(
                      UpdateHeaderLines(updated),
                    ),
                    state,
                  ),
                  const SizedBox(height: 30),

                  // --- 2. TABLE CALL (Passes context to build method) ---
                  _buildTable(context, state.filteredEntries, baseStyle),

                  const SizedBox(height: 40),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildSectionList(
                          context,
                          state.footerLeftLines,
                          (updated) => context.read<DiaryBloc>().add(
                            UpdateFooterLines(FooterSection.left, updated),
                          ),
                          state,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildSectionList(
                          context,
                          state.footerRightLines,
                          (updated) => context.read<DiaryBloc>().add(
                            UpdateFooterLines(FooterSection.right, updated),
                          ),
                          state,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  _buildSectionList(
                    context,
                    state.footerBottomLines,
                    (updated) => context.read<DiaryBloc>().add(
                      UpdateFooterLines(FooterSection.bottom, updated),
                    ),
                    state,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionList(
    BuildContext context,
    List<HeaderLine> lines,
    Function(List<HeaderLine>) onUpdate,
    DiaryState state,
  ) {
    if (lines.isEmpty) {
      return InkWell(
        onTap: () => onUpdate([HeaderLine(text: "New Line", fontSize: 12)]),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: const Center(
            child: Text("+ Add Line", style: TextStyle(color: Colors.grey)),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < lines.length; i++)
          InkWell(
            onTap: () => _editLine(context, lines[i], (newLine) {
              List<HeaderLine> newList = List.from(lines);
              newList[i] = newLine;
              onUpdate(newList);
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: _buildLineText(lines[i], state),
            ),
          ),
      ],
    );
  }

  Widget _buildLineText(HeaderLine line, DiaryState state) {
    TextAlign align;
    switch (line.align) {
      case 'left':
        align = TextAlign.left;
        break;
      case 'right':
        align = TextAlign.right;
        break;
      case 'center':
      default:
        align = TextAlign.center;
        break;
    }
    return Text(
      _processText(line.text, state),
      textAlign: align,
      style: TextStyle(
        fontSize: line.fontSize,
        fontWeight: line.isBold ? FontWeight.bold : FontWeight.normal,
        decoration: line.isUnderlined
            ? TextDecoration.underline
            : TextDecoration.none,
        color: Colors.black,
        fontFamily: state.theme.fontFamily,
      ),
    );
  }

  // --- 3. TABLE WIDGET (Using _confirmDelete) ---
  Widget _buildTable(
    BuildContext context,
    List<WorkEntry> entries,
    TextStyle style,
  ) {
    if (entries.isEmpty) return const Center(child: Text("No Data"));
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              border: TableBorder.all(color: Colors.black45),
              headingRowColor: MaterialStateProperty.all(Colors.grey.shade200),
              columns: [
                DataColumn(
                  label: Text(
                    "Date",
                    style: style.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "Particulars",
                    style: style.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    "Actions",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: entries.map((e) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        DateFormat('dd-MM-yyyy').format(e.date),
                        style: style,
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 300,
                        child: Text(e.particulars, style: style),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => showEditEntryDialog(context, e),
                          ),
                          // --- HERE IS THE DELETE BUTTON USING THE FUNCTION ---
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(
                              context,
                              e,
                            ), // Calling the function defined above
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
