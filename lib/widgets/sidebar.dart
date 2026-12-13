
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/state/app_state.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final open = s.tasks.where((t) => !t.done).length;
    final done = s.tasks.length - open;

    return SizedBox(
      width: 196,
      child: Column(
        children: [
          const SizedBox(height: 16),

          NavItem(
            Icons.menu,
            'Tasks',
            NavPage.tasks,
            count: open,
            top: true,
          ),

          NavItem(Icons.search, 'Search', NavPage.search),

          NavItem(
            Icons.check,
            'Completed',
            NavPage.done,
            count: done,
          ),

          const Spacer(),

          NavAction(
            Icons.widgets_outlined,
            'Open widget',
            () async {
              try {
                final windows = await WindowController.getAll();

                for (final window in windows) {
                  final args = jsonDecode(window.arguments);

                  if (args is Map && args['type'] == 'floating') {
                    await window.show();
                    return;
                  }
                }

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Floating widget window not found.'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Could not open widget: $e'),
                    ),
                  );
                }
              }
            },
          ),

          NavItem(
            Icons.settings_outlined,
            'Settings',
            NavPage.settings,
            top: true,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class NavItem extends StatelessWidget {
  const NavItem(
    this.icon,
    this.label,
    this.page, {
    super.key,
    this.count,
    this.top = false,
  });

  final IconData icon;
  final String label;
  final NavPage page;
  final int? count;
  final bool top;

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final sel = s.page == page;
    final fg = sel ? fixedInk : p.ink;

    return InkWell(
      hoverColor: p.yellow.withAlpha(120),
      onTap: () => s.setPage(page),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: sel ? p.orange : null,
          border: Border(
            top: top ? BorderSide(color: p.ink) : BorderSide.none,
            bottom: BorderSide(color: p.ink),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 10),
            Text(
              label,
              style: mono(
                fg,
                weight: sel ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            const Spacer(),
            if (count != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: fg, width: 1.5),
                ),
                child: Text('$count', style: mono(fg, size: 12)),
              ),
          ],
        ),
      ),
    );
  }
}

class NavAction extends StatelessWidget {
  const NavAction(
    this.icon,
    this.label,
    this.action, {
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return InkWell(
      hoverColor: p.yellow.withAlpha(120),
      onTap: action,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: p.ink),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: p.ink),
            const SizedBox(width: 10),
            Text(label, style: mono(p.ink)),
          ],
        ),
      ),
    );
  }
}
