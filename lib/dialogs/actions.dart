import 'package:flutter/material.dart';
import 'package:getitdone/models/task.dart';
import 'package:getitdone/state/app_state.dart';

void toast(BuildContext c, String msg, {SnackBarAction? action}) {
  final m = ScaffoldMessenger.of(c);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(msg), action: action, duration: const Duration(seconds: 4)));
}

void deleteTask(BuildContext c, Task t) {
  final s = Scope.read(c);
  final i = s.tasks.indexOf(t);
  s.change(() => s.tasks.remove(t));
  toast(c, 'Task deleted',
      action: SnackBarAction(label: 'Undo', onPressed: () => s.change(() => s.tasks.insert(i.clamp(0, s.tasks.length), t))));
}
