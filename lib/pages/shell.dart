import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/dialogs/task_form.dart';
import 'package:getitdone/pages/search_page.dart';
import 'package:getitdone/pages/settings_page.dart';
import 'package:getitdone/pages/tasks_page.dart';
import 'package:getitdone/state/app_state.dart';
import 'package:getitdone/widgets/neobox.dart';
import 'package:getitdone/widgets/sidebar.dart';



class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final Widget body = switch (s.page) {
      NavPage.tasks => const TasksPage(key: ValueKey('tasks'), done: false),
      NavPage.done => const TasksPage(key: ValueKey('done'), done: true),
      NavPage.search => const SearchPage(key: ValueKey('search')),
      NavPage.settings => const SettingsPage(key: ValueKey('settings')),
    };
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () => showTaskForm(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 8),
              child: NeoBox(
                shadow: 8,
                child: Row(children: [
                  const Sidebar(),
                  VerticalDivider(width: 2, thickness: 2, color: p.ink),
                  Expanded(child: body),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}