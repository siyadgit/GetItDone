
import 'dart:async';


import 'package:getitdone/database/database-helper.dart';
import 'package:getitdone/models/task.dart';
import 'package:sqflite/sqflite.dart';

class TaskRepository {
  TaskRepository(this.helper);

  final DatabaseHelper helper;

  final StreamController<void> _changes =
      StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  bool _watching = false;

  Future<List<Task>> all() async {
    final db = await helper.database;
    final rows = await db.query('tasks');

    return rows.map((row) => Task.fromJson(row)).toList();
  }

  Future<void> save(Task task) async {
    final db = await helper.database;

    await db.insert(
      'tasks',
      task.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    _changes.add(null);
  }

  Future<void> delete(String id) async {
    final db = await helper.database;

    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );

    _changes.add(null);
  }

  Future<void> startWatching() async {
    if (_watching) return;
    _watching = true;
  }

  Future<void> dispose() async {
    await _changes.close();
  }
}
