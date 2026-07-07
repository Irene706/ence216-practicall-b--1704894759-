import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'student.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;
  static final List<Student> _memoryStudents = <Student>[];
  static int _nextMemoryId = 1;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'student_records.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE students(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            indexNo TEXT NOT NULL UNIQUE,
            fullName TEXT NOT NULL,
            programme TEXT NOT NULL,
            level INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertStudent(Student s) async {
    if (kIsWeb) {
      final student = Student(
        id: s.id ?? _nextMemoryId++,
        indexNo: s.indexNo,
        fullName: s.fullName,
        programme: s.programme,
        level: s.level,
      );
      _memoryStudents.removeWhere((item) => item.indexNo == student.indexNo);
      _memoryStudents.add(student);
      return student.id!;
    }

    final db = await database;
    return db.insert(
      'students',
      s.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Student>> allStudents() async {
    if (kIsWeb) {
      final rows = List<Student>.of(_memoryStudents)
        ..sort((a, b) => a.fullName.compareTo(b.fullName));
      return rows;
    }

    final db = await database;
    final rows = await db.query('students', orderBy: 'fullName ASC');
    return rows.map(Student.fromMap).toList();
  }

  Future<int> updateStudent(Student s) async {
    if (kIsWeb) {
      final index = _memoryStudents.indexWhere((item) => item.id == s.id);
      if (index == -1) return 0;
      _memoryStudents[index] = s;
      return 1;
    }

    final db = await database;
    return db.update(
      'students',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    if (kIsWeb) {
      final before = _memoryStudents.length;
      _memoryStudents.removeWhere((item) => item.id == id);
      return before - _memoryStudents.length;
    }

    final db = await database;
    return db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}