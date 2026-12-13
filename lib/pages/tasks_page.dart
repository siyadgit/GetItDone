
import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/dialogs/actions.dart';
import 'package:getitdone/dialogs/dialog_frame.dart';
import 'package:getitdone/dialogs/task_form.dart';
import 'package:getitdone/models/task.dart';
import 'package:getitdone/state/app_state.dart';
import 'package:getitdone/widgets/empty.dart';
import 'package:getitdone/widgets/header.dart';
import 'package:getitdone/widgets/neo_button.dart';
import 'package:getitdone/widgets/tag.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key, required this.done});
  final bool done;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  late final TextEditingController ctrl;

  @override
  void initState() {
    super.initState();
    ctrl = TextEditingController(text: Scope.read(context).query);
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final list = s.visible(widget.done);
    final title = (widget.done ? 'Completed' : 'Tasks') + (s.cat != null ? ' · ${s.cat}' : '');
    return Column(children: [
      Header(title, children: [
        Row(children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              style: mono(p.ink),
              decoration: deco(p, hint: 'Title or notes'),
              onChanged: (v) => s.change(() => s.query = v),
            ),
          ),
          const SizedBox(width: 12),
          if (widget.done)
            NeoButton('Clear all', danger: true, onTap: () {
              final n = s.tasks.where((t) => t.done).length;
              s.change(() => s.tasks.removeWhere((t) => t.done));
              toast(context, '$n completed tasks deleted');
            })
          else
            NeoButton('New task', primary: true, onTap: () => showTaskForm(context)),
        ]),
        if (!widget.done) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            for (final f in ['All', 'Today', 'Upcoming', 'High'])
              GestureDetector(
                onTap: () => s.change(() => s.filter = f),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: s.filter == f ? p.orange : p.panel,
                      border: Border.all(color: fixedInk, width: 1.5),
                    ),
                    child: Text(f, style: mono(s.filter == f ? fixedInk : p.ink, size: 12, weight: s.filter == f ? FontWeight.w700 : FontWeight.w400)),
                  ),
                ),
              ),
          ]),
        ],
      ]),
      Expanded(
        child: list.isEmpty
            ? Align(
                alignment: Alignment.topLeft,
                child: widget.done
                    ? const Empty('No completed tasks', 'Finished tasks will show up here.')
                    : const Empty('No tasks here', 'Press New task to write one.'),
              )
            : ListView(children: [for (final t in list) TaskRow(t, key: ValueKey(t.id))]),
      ),
    ]);
  }
}

class TaskRow extends StatelessWidget {
  const TaskRow(this.t, {super.key});
  final Task t;

  @override
  Widget build(BuildContext context) {
    final s = Scope.read(context);
    final p = Pal.of(context);
    return InkWell(
      hoverColor: p.yellow.withAlpha(90),
      onTap: () => showTaskPopup(context, t.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tooltip(
            message: t.done ? 'Mark as open' : 'Mark as done',
            child: GestureDetector(
              onTap: () => s.change(() => t.done = !t.done),
              child: Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(color: t.done ? p.orange : p.panel, border: Border.all(color: p.ink, width: 2)),
                child: t.done ? const Icon(Icons.check, size: 16, color: fixedInk) : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                t.title,
                style: head(t.done ? p.mute : p.ink).copyWith(decoration: t.done ? TextDecoration.lineThrough : null),
              ),
              const SizedBox(height: 2),
              MetaRow(t),
            ]),
          ),
          IconButton(
            tooltip: 'Delete task',
            icon: Icon(Icons.close, size: 18, color: p.ink),
            onPressed: () => deleteTask(context, t),
          ),
        ]),
      ),
    );
  }
}
