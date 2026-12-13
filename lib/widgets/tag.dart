import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/models/task.dart';

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.hi = false});
  final String text;
  final bool hi;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: hi ? p.orange : null, border: Border.all(color: p.ink, width: 1.5)),
      child: Text(text, style: mono(hi ? fixedInk : p.ink, size: 11)),
    );
  }
}

class MetaRow extends StatelessWidget {
  const MetaRow(this.t, {super.key});
  final Task t;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Row(children: [
      Tag(t.pri, hi: t.pri == 'High'),
      Tag(t.cat),
      Text(fmtDate(t.due), style: mono(p.mute, size: 12)),
    ]);
  }
}
