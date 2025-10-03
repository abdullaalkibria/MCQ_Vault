import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../db/db_helper.dart';
import '../models/mcq.dart';

class CreateQuestionScreen extends StatefulWidget {
  const CreateQuestionScreen({super.key});
  @override
  State<CreateQuestionScreen> createState() => _CreateQuestionScreenState();
}

class _CreateQuestionScreenState extends State<CreateQuestionScreen> {
  String? selectedCourse;
  List<String> courses = [];
  final TextEditingController numController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final all = await DBHelper().getAllQuestions();
    setState(() => courses = all.map((e) => e.course).toSet().toList());
  }

  /// ✅ Fetch Course-wise Count from DB
  Future<List<Map<String, dynamic>>> _getCourseWiseCount() async {
    return await DBHelper().getCourseWiseMCQCount();
  }

  /// ✅ Show Table of Course-Wise MCQ Count
  Future<void> _showCourseCountDialog() async {
    final data = await _getCourseWiseCount();
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ No data found in database!')));
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("📊 Number of MCQs per Course"),
        content: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.blue.shade100),
            columns: const [
              DataColumn(label: Text('Course')),
              DataColumn(label: Text('Number of MCQs')),
            ],
            rows: data.map((row) {
              return DataRow(cells: [
                DataCell(Text(row['course'].toString())),
                DataCell(Text(row['count'].toString())),
              ]);
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close")),
        ],
      ),
    );
  }

  Future<void> _generatePDF() async {
    if (selectedCourse == null || numController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Please select course and number')));
      return;
    }

    final questions = await DBHelper()
        .getQuestionsByCourse(selectedCourse!, int.parse(numController.text));

    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('❌ No questions found for this course')));
      return;
    }

    final pdfQ = pw.Document();
    final pdfA = pw.Document();
    final margin = pw.EdgeInsets.all(72); // 1 inch margin

    // ✅ Questions PDF with MultiPage
    pdfQ.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: margin,
        build: (pw.Context context) {
          return [
            pw.Center(
              child: pw.Text('MCQ Paper - $selectedCourse',
                  style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 20),
            pw.ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, i) {
                  final q = questions[i];
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 10),
                    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                      pw.Text('${i + 1}. ${q.question}', style: pw.TextStyle(fontSize: 14)),
                      pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 20),
                          child: pw.Column(children: [
                            pw.Row(children: [pw.Text('A) '), pw.Expanded(child: pw.Text(q.optionA))]),
                            pw.Row(children: [pw.Text('B) '), pw.Expanded(child: pw.Text(q.optionB))]),
                            pw.Row(children: [pw.Text('C) '), pw.Expanded(child: pw.Text(q.optionC))]),
                            pw.Row(children: [pw.Text('D) '), pw.Expanded(child: pw.Text(q.optionD))]),
                          ])),
                    ]),
                  );
                }),
          ];
        }));

    // ✅ Answer Key PDF with MultiPage
    pdfA.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: margin,
        build: (pw.Context context) {
          return [
            pw.Center(
              child: pw.Text('Answer Key - $selectedCourse',
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 20),
            pw.ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, i) {
                  return pw.Text('${i + 1}. ${questions[i].answer}',
                      style: pw.TextStyle(fontSize: 14));
                }),
          ];
        }));

    await Printing.sharePdf(bytes: await pdfQ.save(), filename: 'Questions.pdf');
    await Printing.sharePdf(bytes: await pdfA.save(), filename: 'Answers.pdf');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Generate MCQ Paper',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(),

            /// ✅ Existing Dropdown
            DropdownButtonFormField<String>(
              value: selectedCourse,
              decoration: InputDecoration(
                labelText: 'Select Course',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.book),
              ),
              items: courses
                  .map((course) =>
                  DropdownMenuItem(value: course, child: Text(course)))
                  .toList(),
              onChanged: (val) => setState(() => selectedCourse = val),
            ),
            const SizedBox(height: 10),

            /// ✅ Existing Number Field
            TextField(
              controller: numController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Number of Questions',
                prefixIcon: const Icon(Icons.format_list_numbered),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),
            /// ✅ Existing PDF Button
            ElevatedButton.icon(
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Generate PDF'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              onPressed: _generatePDF,
            ),
            const SizedBox(height: 10),

            /// ✅ New Button for Viewing MCQ Count
            ElevatedButton.icon(
              icon: const Icon(Icons.bar_chart),
              label: const Text('View Number of Questions Per Course'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
              ),
              onPressed: _showCourseCountDialog,
            ),
          ],
        ),
      ),
    );
  }
}
