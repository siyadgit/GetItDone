

import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';

class Empty extends StatelessWidget {
  const Empty(this.title, this.body, {super.key});
  final String title, body;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: head(p.ink, size: 18)),
        const SizedBox(height: 4),
        Text(body, style: mono(p.mute)),
      ]),
    );
  }
}