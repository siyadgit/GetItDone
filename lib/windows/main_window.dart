
import 'package:flutter/material.dart';
import 'package:getitdone/design/palette.dart';
import 'package:getitdone/design/style.dart';
import 'package:getitdone/pages/shell.dart';
import 'package:getitdone/state/app_state.dart';
import 'package:getitdone/database/database-helper.dart';
import 'package:getitdone/database/task_repository.dart';
import 'package:getitdone/widget/startup_animation.dart';


Future<void> runMainWindow() async {
  print('MAIN 1: Creating AppState');

  final state = AppState(
    TaskRepository(DatabaseHelper.instance),
  );

  print('MAIN 2: Loading app data');

  try {
    await state.load();
    print('MAIN 3: App data loaded');
  } catch (e, stack) {
    print('MAIN ERROR: $e');
    print(stack);
    rethrow;
  }

  print('MAIN 4: Starting main UI');

  runApp(
    Scope(
      state: state,
      child: const TasklistApp(),
    ),
  );

  print('MAIN 5: runApp called');
}


class TasklistApp extends StatelessWidget {
  const TasklistApp({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);

    return MaterialApp(
      title: 'GetItDone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: p.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: p.orange,
          brightness: p == Pal.dark
              ? Brightness.dark
              : Brightness.light,
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          width: 360,
          backgroundColor: p.ink,
          contentTextStyle: mono(
            p.bg,
            weight: FontWeight.w700,
          ),
          actionTextColor: p.yellow,
          shape: const RoundedRectangleBorder(),
        ),
      ),
      home: const StartupAnimation(
        child: Shell(),
      ),
    );
  }
}
