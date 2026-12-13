import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/dialogs/task_popup.dart';
import 'package:getitdone/widgets/neobox.dart';

Future<void> showTaskPopup(BuildContext c, String id) =>
    showDialog(context: c, barrierColor: const Color(0x8C141414), builder: (_) => TaskPopup(id));



class DialogFrame extends StatelessWidget {
  const DialogFrame({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 8),
            child: NeoBox(
              shadow: 8,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(color: p.yellow, border: Border(bottom: BorderSide(color: p.ink, width: 2))),
                    child: Text(title, style: head(fixedInk, size: 22)),
                  ),
                  Padding(padding: const EdgeInsets.all(20), child: child),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}