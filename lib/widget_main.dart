import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/legacy.dart';
import 'package:window_manager/window_manager.dart';

const cream = Color(0xFFF6E7CF);
const ink = Color(0xFF141414);
const yellow = Color(0xFFFBD92F);
const orange = Color(0xFFF47B2A);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  final options = WindowOptions(
    size: const Size(320, 460),
    alwaysOnTop: true,
    skipTaskbar: true,
    titleBarStyle: TitleBarStyle.hidden,
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setAlignment(Alignment.topRight);
    await windowManager.show();
  });
  runApp(const WidgetApp());
}

class WidgetApp extends StatelessWidget {
  const WidgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoWidget(),
    );
  }
}

class Item {
  Item(this.text, [this.done = false]);
  String text;
  bool done;
}

class TodoWidget extends StatefulWidget {
  const TodoWidget({super.key});

  @override
  State<TodoWidget> createState() => _TodoWidgetState();
}

class _TodoWidgetState extends State<TodoWidget> {
  final items = <Item>[];
  final ctrl = TextEditingController();
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    prefs = await SharedPreferences.getInstance();
    final saved = prefs!.getStringList('items') ?? [];
    setState(() {
      items.addAll(saved.map((s) => Item(s.substring(1), s[0] == '1')));
    });
  }

  void save() {
    prefs?.setStringList(
      'items',
      items.map((i) => '${i.done ? 1 : 0}${i.text}').toList(),
    );
  }

  void add() {
    final t = ctrl.text.trim();
    if (t.isEmpty) return;
    setState(() => items.add(Item(t)));
    ctrl.clear();
    save();
  }

  @override
  Widget build(BuildContext context) {
    const mono = TextStyle(fontFamily: 'Consolas', fontSize: 14, color: ink);
    return Scaffold(
      backgroundColor: cream,
      body: Container(
        decoration: BoxDecoration(border: Border.all(color: ink, width: 2)),
        child: Column(
          children: [
            DragToMoveArea(
              child: Container(
                color: yellow,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Text('TODO LIST',
                        style: TextStyle(
                            fontFamily: 'Consolas',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ink)),
                    const Spacer(),
                    InkWell(
                      onTap: () => windowManager.close(),
                      child: const Icon(Icons.close, size: 18, color: ink),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 2, thickness: 2, color: ink),
            Expanded(
              child: ListView(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() => item.done = !item.done);
                              save();
                            },
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: item.done ? orange : cream,
                                border: Border.all(color: ink, width: 2),
                              ),
                              child: item.done
                                  ? const Icon(Icons.check, size: 14, color: ink)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.text,
                              style: mono.copyWith(
                                decoration: item.done ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              setState(() => items.remove(item));
                              save();
                            },
                            child: const Icon(Icons.close, size: 16, color: ink),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 2, thickness: 2, color: ink),
            Padding(
              padding: const EdgeInsets.all(10),
              child: TextField(
                controller: ctrl,
                style: mono,
                onSubmitted: (_) => add(),
                decoration: const InputDecoration(
                  hintText: 'Add a task and press Enter',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: ink, width: 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
