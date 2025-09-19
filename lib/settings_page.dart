import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Box tasksBox;
  late Box habitsBox;
  late Box moodsBox;

  @override
  void initState() {
    super.initState();
    tasksBox = Hive.box('tasksBox');
    habitsBox = Hive.box('habitsBox');
    moodsBox = Hive.box('moodsBox');
  }

  Future<void> _generateAllDataPdf() async {
    final pdf = pw.Document();

    final tasks = tasksBox.get('tasks', defaultValue: {});
    final habits = habitsBox.get('habits', defaultValue: {});
    final moods = moodsBox.get('moods', defaultValue: {});

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, text: 'Kawaii Companion Report'),
          pw.Header(level: 1, text: 'Tasks'),
          pw.Text(tasks.toString()),
          pw.Header(level: 1, text: 'Habits'),
          pw.Text(habits.toString()),
          pw.Header(level: 1, text: 'Moods'),
          pw.Text(moods.toString()),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  Future<void> _generateIndividualChartPdf(String type, String period) async {
    final pdf = pw.Document();

    final dataBox = type == "Tasks"
        ? tasksBox
        : type == "Habits"
        ? habitsBox
        : moodsBox;

    final data = dataBox.get(type.toLowerCase(), defaultValue: {});

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              '$type Report - $period',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 12),
            pw.Text(data.toString()),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final pastelPurple = Color(0xFFC7CEEA);
    final pastelPink = Color(0xFFFFC1CC);
    final pastelGreen = Color(0xFFB5EAD7);
    final pastelPeach = Color(0xFFFFDAC1);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: pastelPurple,
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Export All Data
            Card(
              color: pastelPink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                title: const Text('Export All Data (PDF)'),
                trailing: IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: _generateAllDataPdf,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Export Individual Charts
            Card(
              color: pastelGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    const Text('Export Individual Chart (PDF)'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ["Tasks", "Habits", "Moods"].map((type) {
                        return ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: pastelPeach,
                          ),
                          onPressed: () => _showPeriodDialog(type),
                          child: Text(type),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPeriodDialog(String type) {
    String period = "Daily";
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Select Period for $type'),
        content: StatefulBuilder(
          builder: (context, setStateDialog) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile(
                title: const Text('Daily'),
                value: "Daily",
                groupValue: period,
                onChanged: (val) => setStateDialog(() => period = val!),
              ),
              RadioListTile(
                title: const Text('Weekly'),
                value: "Weekly",
                groupValue: period,
                onChanged: (val) => setStateDialog(() => period = val!),
              ),
              RadioListTile(
                title: const Text('Monthly'),
                value: "Monthly",
                groupValue: period,
                onChanged: (val) => setStateDialog(() => period = val!),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _generateIndividualChartPdf(type, period);
            },
            child: const Text("Generate PDF"),
          ),
        ],
      ),
    );
  }
}
