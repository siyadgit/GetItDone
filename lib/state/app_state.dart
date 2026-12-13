
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:getitdone/models/task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:getitdone/database/task_repository.dart';

enum NavPage { tasks, search, done, settings }

class AppState extends ChangeNotifier {
  AppState(this.repo);

  final TaskRepository repo;

  List<Task> tasks = [];

  NavPage page = NavPage.tasks;
  String filter = 'All', query = '', theme = 'system', defCat = 'Work';
  String? cat;

  late SharedPreferences _prefs;

  Timer? _syncTimer;
  StreamSubscription<void>? _changesSubscription;
  bool _refreshing = false;

  String _signature(List<Task> list) {
    final values = list.map((t) => jsonEncode(t.toJson())).toList()
      ..sort();
    return values.join('|');
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();

    theme = _prefs.getString('theme') ?? 'system';
    defCat = _prefs.getString('defCat') ?? 'Work';

    tasks = await repo.all();

    if (_prefs.getBool('seeded') != true) {
      await _prefs.setBool('seeded', true);

      if (tasks.isEmpty) {
        final n = DateTime.now();
        final d = DateTime(n.year, n.month, n.day);

        await repo.save(Task(
          id: '1',
          title: 'Send the project brief',
          cat: 'Work',
          pri: 'High',
          due: d,
        ));

        await repo.save(Task(
          id: '2',
          title: 'Read chapter 4',
          cat: 'Study',
          due: d.add(const Duration(days: 2)),
        ));

        tasks = await repo.all();
      }
    }

    await repo.startWatching();

    // Listen for changes made in this Flutter engine.
    _changesSubscription = repo.changes.listen((_) {
      refreshFromDatabase();
    });

    // Also check SQLite regularly to detect changes
    // made by the other Flutter window.
    _syncTimer = Timer.periodic(
      const Duration(milliseconds: 700),
      (_) => refreshFromDatabase(),
    );
  }

  Future<void> refreshFromDatabase() async {
    if (_refreshing) return;

    _refreshing = true;

    try {
      final latest = await repo.all();

      if (_signature(latest) != _signature(tasks)) {
        tasks = latest;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Main database sync error: $e');
    } finally {
      _refreshing = false;
    }
  }

  void change(VoidCallback fn) {
    final before = {
      for (final t in tasks) t.id: jsonEncode(t.toJson())
    };

    fn();

    final nowIds = <String>{};

    for (final t in tasks) {
      nowIds.add(t.id);

      if (before[t.id] != jsonEncode(t.toJson())) {
        repo.save(t);
      }
    }

    for (final id in before.keys) {
      if (!nowIds.contains(id)) {
        repo.delete(id);
      }
    }

    _prefs.setString('theme', theme);
    _prefs.setString('defCat', defCat);

    notifyListeners();
  }

  void setPage(NavPage p, {String? category}) => change(() {
        page = p;
        query = '';
        cat = category;
        filter = 'All';
      });

  Task? byId(String id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }

    return null;
  }

  List<Task> visible(bool done) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endToday = DateTime(
      now.year,
      now.month,
      now.day,
      23,
      59,
      59,
    );

    final q = query.toLowerCase();

    final list = tasks.where((t) {
      if (t.done != done) return false;

      if (q.isNotEmpty &&
          !'${t.title} ${t.notes}'.toLowerCase().contains(q)) {
        return false;
      }

      if (cat != null && t.cat != cat) return false;

      if (done) return true;

      switch (filter) {
        case 'Today':
          return t.due != null &&
              !t.due!.isBefore(today) &&
              !t.due!.isAfter(endToday);

        case 'Upcoming':
          return t.due != null && t.due!.isAfter(endToday);

        case 'High':
          return t.pri == 'High';

        default:
          return true;
      }
    }).toList();

    list.sort(
      (a, b) => (a.due ?? DateTime(9999))
          .compareTo(b.due ?? DateTime(9999)),
    );

    return list;
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _changesSubscription?.cancel();
    super.dispose();
  }
}

class Scope extends InheritedNotifier<AppState> {
  const Scope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;

  static AppState read(BuildContext c) =>
      c.getInheritedWidgetOfExactType<Scope>()!.notifier!;
}
