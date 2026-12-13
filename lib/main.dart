
import 'dart:convert';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'windows/floating_window.dart';
import 'windows/main_window.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  print('START 1: Flutter initialized');

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  print('START 2: SQLite initialized');

  final controller = await WindowController.fromCurrentEngine();

  print('START 3: Window controller obtained');

  Map<String, dynamic> arguments = {};

  if (controller.arguments.isNotEmpty) {
    arguments = jsonDecode(controller.arguments);
  }

  final windowType = arguments['type'] ?? 'main';

  print('START 4: Window type = $windowType');

  if (windowType == 'floating') {
    print('START 5: Launching floating window');

    await runFloatingWindow();
  } else {
    print('START 5: Creating floating window');

    await WindowController.create(
      const WindowConfiguration(
        arguments: '{"type":"floating"}',
        hiddenAtLaunch: false,
      ),
    );

    print('START 6: Floating window created');

    await runMainWindow();
  }
}
