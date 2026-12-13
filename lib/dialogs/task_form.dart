import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/dialogs/actions.dart';
import 'package:getitdone/dialogs/dialog_frame.dart';
import 'package:getitdone/models/task.dart';
import 'package:getitdone/state/app_state.dart';
import 'package:getitdone/widgets/neo_button.dart';

Future<void> showTaskForm(BuildContext c, [Task? t]) =>
    showDialog(context: c, barrierColor: const Color(0x8C141414), builder: (_) => TaskForm(t));

class TaskForm extends StatefulWidget {
  const TaskForm(this.task, {super.key});
  final Task? task;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final key = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.task?.title ?? '');
  late final notes = TextEditingController(text: widget.task?.notes ?? '');
  late String cat = widget.task?.cat ?? Scope.read(context).defCat;
  late String pri = widget.task?.pri ?? 'Normal';
  late DateTime? due = widget.task == null ? DateTime.now() : widget.task!.due;

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  void submit() {
    if (!key.currentState!.validate()) return;
    final s = Scope.read(context);
    final d = due == null ? null : DateTime(due!.year, due!.month, due!.day);
    final t = widget.task;
    if (t == null) {
      s.change(() => s.tasks.add(Task(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: title.text.trim(),
            notes: notes.text.trim(),
            cat: cat,
            pri: pri,
            due: d,
          )));
    } else {
      s.change(() {
        t.title = title.text.trim();
        t.notes = notes.text.trim();
        t.cat = cat;
        t.pri = pri;
        t.due = d;
      });
    }
    Navigator.pop(context);
    toast(context, t == null ? 'Task added' : 'Saved changes');
  }

  Widget labeled(Pal p, String label, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: mono(p.ink, size: 12, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          child,
        ]),
      );

  Widget pick(Pal p, String value, List<String> items, ValueChanged<String> on) => DropdownButtonFormField<String>(
        value: value,
        isDense: true,
        dropdownColor: p.panel,
        style: mono(p.ink),
        decoration: deco(p),
        items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
        onChanged: (v) => setState(() => on(v!)),
      );

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return DialogFrame(
      title: widget.task == null ? 'New task' : 'Edit task',
      child: Form(
        key: key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          labeled(
            p,
            'Title',
            TextFormField(
              controller: title,
              autofocus: true,
              style: mono(p.ink),
              decoration: deco(p),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Add a title' : null,
              onFieldSubmitted: (_) => submit(),
            ),
          ),
          labeled(p, 'Notes', TextFormField(controller: notes, minLines: 3, maxLines: 5, style: mono(p.ink), decoration: deco(p))),
          Row(children: [
            Expanded(child: labeled(p, 'Category', pick(p, cat, categories, (v) => cat = v))),
            const SizedBox(width: 12),
            Expanded(child: labeled(p, 'Priority', pick(p, pri, ['Normal', 'High'], (v) => pri = v))),
          ]),
          labeled(
            p,
            'Due date',
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: due ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => due = d);
              },
              child: InputDecorator(
                decoration: deco(p),
                child: Row(children: [
                  Expanded(child: Text(due == null ? 'No date' : '${months[due!.month - 1]} ${due!.day}, ${due!.year}', style: mono(p.ink))),
                  Icon(Icons.calendar_today_outlined, size: 16, color: p.ink),
                ]),
              ),
            ),
          ),
          Wrap(spacing: 10, children: [
            NeoButton(widget.task == null ? 'Add task' : 'Save changes', primary: true, onTap: submit),
            NeoButton('Cancel', onTap: () => Navigator.pop(context)),
          ]),
        ]),
      ),
    );
  }
}
