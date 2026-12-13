import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';

class Header extends StatelessWidget {
  const Header(this.title, {super.key, this.children = const []});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
      decoration: BoxDecoration(color: p.yellow, border: Border(bottom: BorderSide(color: p.ink, width: 2))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: head(fixedInk, size: 30)),
        if (children.isNotEmpty) const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}
