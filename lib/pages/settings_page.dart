
import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/dialogs/actions.dart';
import 'package:getitdone/models/task.dart';
import 'package:getitdone/state/app_state.dart';
import 'package:getitdone/widgets/header.dart';
import 'package:getitdone/widgets/neo_button.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool confirmAll = false;

  Widget line(Pal p, String title, String sub, Widget trailing) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: mono(p.ink)),
              Text(sub, style: mono(p.mute, size: 12)),
            ]),
          ),
          trailing,
        ]),
      );

  Widget dropdown(Pal p, String value, List<String> items, ValueChanged<String> onChanged) => SizedBox(
        width: 150,
        child: DropdownButtonFormField<String>(
          value: value,
          isDense: true,
          dropdownColor: p.panel,
          style: mono(p.ink),
          decoration: deco(p),
          items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
          onChanged: (v) => onChanged(v!),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final doneCount = s.tasks.where((t) => t.done).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Header('Settings'),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              line(p, 'Appearance', 'System follows Windows', dropdown(p, s.theme, ['system', 'light', 'dark'], (v) => s.change(() => s.theme = v))),
              line(p, 'Default category', 'Used for new tasks', dropdown(p, s.defCat, categories, (v) => s.change(() => s.defCat = v))),
              line(p, 'Delete completed', 'Removes $doneCount tasks', NeoButton('Delete', danger: true, onTap: () {
                s.change(() => s.tasks.removeWhere((t) => t.done));
                toast(context, 'Completed tasks deleted');
              })),
              line(p, 'Delete everything', 'Cannot be undone', NeoButton(confirmAll ? 'Confirm delete' : 'Delete all', danger: true, onTap: () {
                if (confirmAll) {
                  s.change(() => s.tasks.clear());
                  setState(() => confirmAll = false);
                  toast(context, 'All tasks deleted');
                } else {
                  setState(() => confirmAll = true);
                }
              })),
              const SizedBox(height: 16),
             Text('Version 2.0.0 · Windows 10 and 11', style: mono(p.mute, size: 12)),
            ]),
          ),
        ),
      ),
    ]);
  }
}