import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/dialogs/actions.dart';
import 'package:getitdone/dialogs/dialog_frame.dart';
import 'package:getitdone/dialogs/task_form.dart';
import 'package:getitdone/state/app_state.dart';
import 'package:getitdone/widgets/neo_button.dart';
import 'package:getitdone/widgets/tag.dart';

Future<void> showTaskPopup(BuildContext c, String id) =>
    showDialog(context: c, barrierColor: const Color(0x8C141414), builder: (_) => TaskPopup(id));

    
class TaskPopup extends StatelessWidget {
  const TaskPopup(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final t = s.byId(id);
    if (t == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
      });
      return const SizedBox.shrink();
    }
    return DialogFrame(
      title: t.title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MetaRow(t),
        const SizedBox(height: 14),
        Text(t.notes.isEmpty ? 'No notes added.' : t.notes, style: mono(t.notes.isEmpty ? p.mute : p.ink)),
        const SizedBox(height: 18),
        Wrap(spacing: 10, runSpacing: 10, children: [
          NeoButton(t.done ? 'Reopen' : 'Mark done', primary: true, onTap: () => s.change(() => t.done = !t.done)),
          NeoButton('Edit', onTap: () => showTaskForm(context, t)),
          NeoButton('Delete', danger: true, onTap: () {
            Navigator.pop(context);
            deleteTask(context, t);
          }),
          NeoButton('Close', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}