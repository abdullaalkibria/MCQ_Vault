import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import '../models/mcq.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;
  Future<List<Map<String, dynamic>>> getCourseWiseMCQCount() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT course, COUNT(*) as count FROM questions GROUP BY course ORDER BY course');
    return result;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, 'mcq_questions.db');
    return await databaseFactory.openDatabase(path,
        options: OpenDatabaseOptions(version: 1, onCreate: _createDB));
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course TEXT,
        question TEXT,
        option_A TEXT,
        option_B TEXT,
        option_C TEXT,
        option_D TEXT,
        answer TEXT
      )
    ''');
  }

  Future<int> insertQuestion(MCQ mcq, {required bool ignoreDuplicate}) async {
    final db = await database;
    final existing = await db.query(
      'questions',
      where:
      'course = ? AND question = ? AND option_A = ? AND option_B = ? AND option_C = ? AND option_D = ? AND answer = ?',
      whereArgs: [
        mcq.course,
        mcq.question,
        mcq.optionA,
        mcq.optionB,
        mcq.optionC,
        mcq.optionD,
        mcq.answer
      ],
    );
    if (existing.isNotEmpty) return -1;
    return await db.insert('questions', mcq.toMap());
  }

  Future<List<Map<String, dynamic>>> getAllQuestionsMap() async {
    final db = await database;
    return await db.query('questions');
  }

  Future<List<MCQ>> getAllQuestions() async {
    final db = await database;
    final result = await db.query('questions');
    return result.map((e) => MCQ.fromMap(e)).toList();
  }

  Future<List<MCQ>> getQuestionsByCourse(String course, int limit) async {
    final db = await database;
    final result = await db.query(
      'questions',
      where: 'LOWER(course) = ?',
      whereArgs: [course.toLowerCase()],
      limit: limit,
    );
    return result.map((e) => MCQ.fromMap(e)).toList();
  }

  Future<int> deleteQuestion(int id) async {
    final db = await database;
    return await db.delete('questions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateQuestion(MCQ mcq) async {
    final db = await database;
    return await db.update('questions', mcq.toMap(),
        where: 'id = ?', whereArgs: [mcq.id]);
  }
}
