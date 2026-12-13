
import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/models/task.dart';
import 'package:getitdone/pages/tasks_page.dart';
import 'package:getitdone/state/app_state.dart';
import 'package:getitdone/widgets/empty.dart';
import 'package:getitdone/widgets/header.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final ctrl = TextEditingController();

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final q = ctrl.text.toLowerCase();
    final results = q.isEmpty
        ? <Task>[]
        : s.tasks.where((t) => '${t.title} ${t.notes} ${t.cat}'.toLowerCase().contains(q)).toList();
    return Column(children: [
      Header('Search', children: [
        TextField(
          controller: ctrl,
          style: mono(p.ink),
          decoration: deco(p, hint: 'Title, notes, or category'),
          onChanged: (_) => setState(() {}),
        ),
      ]),
      Expanded(
        child: q.isEmpty
            ? ListView(children: [
                for (final c in categories)
                  InkWell(
                    hoverColor: p.yellow,
                    onTap: () => s.setPage(NavPage.tasks, category: c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
                      child: Row(children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(border: Border.all(color: p.ink, width: 2)),
                          child: Text(c[0], style: mono(p.ink, weight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 14),
                        Text(c, style: mono(p.ink)),
                        const Spacer(),
                        Text('${s.tasks.where((t) => t.cat == c).length} tasks', style: mono(p.mute, size: 12)),
                      ]),
                    ),
                  ),
              ])
            : results.isEmpty
                ? const Align(alignment: Alignment.topLeft, child: Empty('No matches', 'Try a different word.'))
                : ListView(children: [for (final t in results) TaskRow(t, key: ValueKey(t.id))]),
      ),
    ]);
  }
}
