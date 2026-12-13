import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';

class NeoBox extends StatelessWidget {
  const NeoBox({super.key, required this.child, this.color, this.shadow = 0, this.padding, this.border = 2});
  final Widget child;
  final Color? color;
  final double shadow, border;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.panel,
        border: Border.all(color: p.ink, width: border),
        boxShadow: shadow == 0 ? null : [BoxShadow(color: p.ink, offset: Offset(shadow, shadow))],
      ),
      child: child,
    );
  }
}