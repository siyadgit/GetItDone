
import 'package:flutter/material.dart';
import 'package:getitdone/widget/floating_todo.dart';
import 'package:window_manager/legacy.dart';

Future<void> runFloatingWindow() async {
  print('FLOATING 1: Initializing window manager');

  await windowManager.ensureInitialized();

  const options = WindowOptions(
    size: Size(320, 460),
    minimumSize: Size(280, 300),
    alwaysOnTop: true,
    skipTaskbar: true,
    titleBarStyle: TitleBarStyle.hidden,
    backgroundColor: Colors.transparent,
  );

  print('FLOATING 2: Starting floating UI');

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoWidget(),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      print('FLOATING 3: Showing floating window');

      await windowManager.waitUntilReadyToShow(
        options,
        () async {
          await windowManager.setAlignment(Alignment.topRight);
          await windowManager.show();
          await windowManager.focus();
          print('FLOATING 4: Window shown');
        },
      );
    } catch (e, stack) {
      print('FLOATING WINDOW ERROR: $e');
      print(stack);
    }
  });
}
