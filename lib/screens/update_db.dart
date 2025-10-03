import 'dart:io';
import 'package:filepicker_windows/filepicker_windows.dart';
import 'package:flutter/material.dart';
import 'package:mcq/db/db_helper.dart';
import 'package:mcq/models/mcq.dart';
import 'package:data_table_2/data_table_2.dart';

class UpdateDatabaseScreen extends StatefulWidget {
  const UpdateDatabaseScreen({super.key});

  @override
  State<UpdateDatabaseScreen> createState() => _UpdateDatabaseScreenState();
}

class _UpdateDatabaseScreenState extends State<UpdateDatabaseScreen> {
  List<Map<String, dynamic>> questions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  /// ✅ Load all questions from DB
  Future<void> _loadQuestions() async {
    final data = await DBHelper().getAllQuestionsMap(); // Added in DBHelper
    setState(() => questions = data);
  }

  /// ✅ Open Add Question Dialog
  Future<void> _openAddQuestionDialog() async {
    final courseCtrl = TextEditingController();
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();
    final bCtrl = TextEditingController();
    final cCtrl = TextEditingController();
    final dCtrl = TextEditingController();
    final ansCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('➕ Add New Question'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField(courseCtrl, 'Course', Icons.book),
              _buildTextField(qCtrl, 'Question', Icons.help_outline),
              _buildTextField(aCtrl, 'Option A', Icons.looks_one),
              _buildTextField(bCtrl, 'Option B', Icons.looks_two),
              _buildTextField(cCtrl, 'Option C', Icons.looks_3),
              _buildTextField(dCtrl, 'Option D', Icons.looks_4),
              _buildTextField(ansCtrl, 'Correct Answer', Icons.check_circle_outline),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: () async {
              final mcq = MCQ(
                course: courseCtrl.text,
                question: qCtrl.text,
                optionA: aCtrl.text,
                optionB: bCtrl.text,
                optionC: cCtrl.text,
                optionD: dCtrl.text,
                answer: ansCtrl.text,
              );
              final success = await DBHelper().insertQuestion(mcq, ignoreDuplicate: false);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(success > 0 ? '✅ Question Added' : '⚠️ Duplicate or Failed')),
              );
              _loadQuestions();
            },
          ),
        ],
      ),
    );
  }

  /// ✅ Import from CSV
  Future<void> _importCSV() async {
    final picker = OpenFilePicker()
      ..filterSpecification = {'CSV files': '*.csv'}
      ..defaultExtension = 'csv';

    final fileResult = picker.getFile();
    if (fileResult == null) return;

    final file = File(fileResult.path);
    final lines = await file.readAsLines();

    for (var i = 1; i < lines.length; i++) {
      final parts = lines[i].split(',');
      if (parts.length < 7) continue;

      final mcq = MCQ(
        course: parts[0].trim(),
        question: parts[1].trim(),
        optionA: parts[2].trim(),
        optionB: parts[3].trim(),
        optionC: parts[4].trim(),
        optionD: parts[5].trim(),
        answer: parts[6].trim(),
      );
      await DBHelper().insertQuestion(mcq, ignoreDuplicate: true);
    }

    _loadQuestions();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ CSV Imported Successfully')));
  }

  /// ✅ Delete a Question
  Future<void> _deleteQuestion(int id) async {
    await DBHelper().deleteQuestion(id);
    _loadQuestions();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🗑️ Question Deleted')));
  }

  /// ✅ Edit Question Dialog
  void _editQuestionDialog(Map<String, dynamic> q) {
    final courseCtrl = TextEditingController(text: q['course']);
    final qCtrl = TextEditingController(text: q['question']);
    final aCtrl = TextEditingController(text: q['option_A']);
    final bCtrl = TextEditingController(text: q['option_B']);
    final cCtrl = TextEditingController(text: q['option_C']);
    final dCtrl = TextEditingController(text: q['option_D']);
    final ansCtrl = TextEditingController(text: q['answer']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('✏️ Edit Question'),
        content: SingleChildScrollView(
          child: Column(children: [
            _buildTextField(courseCtrl, 'Course', Icons.book),
            _buildTextField(qCtrl, 'Question', Icons.help_outline),
            _buildTextField(aCtrl, 'Option A', Icons.looks_one),
            _buildTextField(bCtrl, 'Option B', Icons.looks_two),
            _buildTextField(cCtrl, 'Option C', Icons.looks_3),
            _buildTextField(dCtrl, 'Option D', Icons.looks_4),
            _buildTextField(ansCtrl, 'Correct Answer', Icons.check_circle_outline),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton.icon(
            icon: const Icon(Icons.save),
            label: const Text('Save'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: () async {
              final updated = MCQ(
                id: q['id'],
                course: courseCtrl.text,
                question: qCtrl.text,
                optionA: aCtrl.text,
                optionB: bCtrl.text,
                optionC: cCtrl.text,
                optionD: dCtrl.text,
                answer: ansCtrl.text,
              );
              await DBHelper().updateQuestion(updated);
              Navigator.pop(context);
              _loadQuestions();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Question Updated')));
            },
          ),
        ],
      ),
    );
  }

  /// ✅ Styled TextField
  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ✅ Buttons Row
            Row(children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.add_circle),
                label: const Text('Add Question'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                onPressed: _openAddQuestionDialog,
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text('Import from CSV'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                onPressed: _importCSV,
              ),
            ]),
            const SizedBox(height: 20),

            /// ✅ Table Header
            const Text('📋 Saved Questions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(),

            /// ✅ Scrollable Questions Table
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal, // ✅ Horizontal scrolling
                    child: SizedBox(
                      width: 1200, // ✅ Define width larger than screen width to allow scroll
                      child: DataTable2(
                        headingRowColor: WidgetStateProperty.all(Colors.blue.shade100),
                        columnSpacing: 12,
                        horizontalMargin: 12,
                        minWidth: 1000,
                        fixedLeftColumns: 1, // ✅ Optional: Keep ID fixed while scrolling horizontally
                        columns: const [
                          DataColumn2(label: Text('ID'), size: ColumnSize.S),
                          DataColumn2(label: Text('Course'), size: ColumnSize.L),
                          DataColumn2(label: Text('Question'), size: ColumnSize.L),
                          DataColumn2(label: Text('A')),
                          DataColumn2(label: Text('B')),
                          DataColumn2(label: Text('C')),
                          DataColumn2(label: Text('D')),
                          DataColumn2(label: Text('Ans'), size: ColumnSize.S),
                          DataColumn2(label: Text('Actions')),
                        ],

                        // ✅ Vertical scroll with sticky header
                        rows: List<DataRow>.generate(
                          questions.length,
                              (index) {
                            final q = questions[index];
                            return DataRow(cells: [
                              DataCell(Text(q['id'].toString())),
                              DataCell(Text(q['course'] ?? '')),
                              DataCell(Text(q['question'] ?? '')),
                              DataCell(Text(q['option_A'] ?? '')),
                              DataCell(Text(q['option_B'] ?? '')),
                              DataCell(Text(q['option_C'] ?? '')),
                              DataCell(Text(q['option_D'] ?? '')),
                              DataCell(Text(q['answer'] ?? '')),
                              DataCell(Row(children: [
                                IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editQuestionDialog(q)),
                                IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteQuestion(q['id'])),
                              ])),
                            ]);
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
