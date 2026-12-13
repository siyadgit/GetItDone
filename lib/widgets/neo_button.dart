import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/widgets/neobox.dart';

class NeoButton extends StatefulWidget {
  const NeoButton(this.label, {super.key, required this.onTap, this.primary = false, this.danger = false});
  final String label;
  final VoidCallback onTap;
  final bool primary, danger;

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool down = false, hover = false;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final bg = widget.primary
        ? p.orange
        : (widget.danger && hover ? const Color(0xFFE5483B) : p.panel);
    final fg = widget.primary ? fixedInk : (widget.danger && hover ? Colors.white : p.ink);
    final off = down ? 1.0 : 3.0;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: widget.onTap,
        child: Padding(
          padding: EdgeInsets.only(left: 3 - off, top: 3 - off, right: off, bottom: off),
          child: NeoBox(
            color: bg,
            shadow: off,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(widget.label, style: mono(fg, weight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}
