
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:getitdone/models/task.dart';
import 'package:getitdone/database/database-helper.dart';
import 'package:getitdone/database/task_repository.dart';
import 'package:window_manager/legacy.dart';

const cream = Color(0xFFF6E7CF);
const ink = Color(0xFF141414);
const yellow = Color(0xFFFBD92F);
const orange = Color(0xFFF47B2A);

class TodoWidget extends StatefulWidget {
  const TodoWidget({super.key});

  @override
  State<TodoWidget> createState() => _TodoWidgetState();
}

class _TodoWidgetState extends State<TodoWidget> {
  final items = <Task>[];
  final ctrl = TextEditingController();

  final TaskRepository repo =
      TaskRepository(DatabaseHelper.instance);

  Timer? syncTimer;

  bool loading = true;
  bool refreshing = false;

  String signature(List<Task> list) {
    final values = list.map((t) => jsonEncode(t.toJson())).toList()
      ..sort();
    return values.join('|');
  }

  @override
  void initState() {
    super.initState();

    load();

    // Refresh from the same SQLite database used by the main app.
    syncTimer = Timer.periodic(
      const Duration(milliseconds: 700),
      (_) => load(),
    );
  }

  @override
  void dispose() {
    syncTimer?.cancel();
    ctrl.dispose();
    super.dispose();
  }

  Future<void> load() async {
    if (refreshing) return;

    refreshing = true;

    try {
      final saved = await repo.all();

      if (!mounted) return;

      if (signature(saved) != signature(items) || loading) {
        setState(() {
          items
            ..clear()
            ..addAll(saved);

          loading = false;
        });
      }
    } catch (e) {
      debugPrint('Floating database sync error: $e');
    } finally {
      refreshing = false;
    }
  }

  Future<void> add() async {
    final text = ctrl.text.trim();

    if (text.isEmpty) return;

    final task = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: text,
      cat: 'Work',
      pri: 'Normal',
    );

    ctrl.clear();

    try {
      await repo.save(task);
      await load();
    } catch (e) {
      debugPrint('Floating add error: $e');
    }
  }

  Future<void> toggle(Task item) async {
    setState(() {
      item.done = !item.done;
    });

    try {
      await repo.save(item);
    } catch (e) {
      debugPrint('Floating update error: $e');
      await load();
    }
  }

  Future<void> remove(Task item) async {
    try {
      await repo.delete(item.id);
      await load();
    } catch (e) {
      debugPrint('Floating delete error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    const mono = TextStyle(
      fontFamily: 'Consolas',
      fontSize: 14,
      color: ink,
    );

    return Scaffold(
      backgroundColor: cream,
      body: Container(
        decoration: BoxDecoration(
          border: Border.all(color: ink, width: 2),
        ),
        child: Column(
          children: [
            DragToMoveArea(
              child: Container(
                color: yellow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Text(
                      'TODO LIST',
                      style: TextStyle(
                        fontFamily: 'Consolas',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => windowManager.close(),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(
              height: 2,
              thickness: 2,
              color: ink,
            ),

            Expanded(
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : ListView(
                      children: [
                        for (final item in items)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => toggle(item),
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: item.done ? orange : cream,
                                      border: Border.all(
                                        color: ink,
                                        width: 2,
                                      ),
                                    ),
                                    child: item.done
                                        ? const Icon(
                                            Icons.check,
                                            size: 14,
                                            color: ink,
                                          )
                                        : null,
                                  ),
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: mono.copyWith(
                                      decoration: item.done
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),

                                InkWell(
                                  onTap: () => remove(item),
                                  child: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),

            const Divider(
              height: 2,
              thickness: 2,
              color: ink,
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: TextField(
                controller: ctrl,
                style: mono,
                onSubmitted: (_) => add(),
                decoration: const InputDecoration(
                  hintText: 'Add a task and press Enter',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(
                      color: ink,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
