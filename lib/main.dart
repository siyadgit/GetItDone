import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ───────────────────────── Model & state ─────────────────────────

const categories = ['Work', 'Personal', 'Study', 'Health', 'Home'];
const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

class Task {
  Task({
    required this.id,
    required this.title,
    this.notes = '',
    this.cat = 'Work',
    this.pri = 'Normal',
    this.due,
    this.done = false,
  });

  String id, title, notes, cat, pri;
  DateTime? due;
  bool done;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'cat': cat,
        'pri': pri,
        'due': due?.toIso8601String(),
        'done': done,
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'],
        title: j['title'],
        notes: j['notes'] ?? '',
        cat: j['cat'] ?? 'Work',
        pri: j['pri'] ?? 'Normal',
        due: j['due'] == null ? null : DateTime.parse(j['due']),
        done: j['done'] ?? false,
      );
}

enum NavPage { tasks, search, done, settings }

class AppState extends ChangeNotifier {
  List<Task> tasks = [];
  NavPage page = NavPage.tasks;
  String filter = 'All', query = '', theme = 'system', defCat = 'Work';
  String? cat;
  late SharedPreferences _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    theme = _prefs.getString('theme') ?? 'system';
    defCat = _prefs.getString('defCat') ?? 'Work';
    final raw = _prefs.getString('tasks');
    if (raw != null) {
      tasks = (jsonDecode(raw) as List).map((e) => Task.fromJson(e)).toList();
    } else {
      final n = DateTime.now();
      final d = DateTime(n.year, n.month, n.day);
      tasks = [
        Task(id: '1', title: 'Send the project brief', notes: 'Attach the final sketches and share with the team before 5 pm.', cat: 'Work', pri: 'High', due: d),
        Task(id: '2', title: 'Read chapter 4', notes: 'Take notes on the layout section.', cat: 'Study', due: d.add(const Duration(days: 2))),
        Task(id: '3', title: 'Book dentist visit', cat: 'Health', due: d.add(const Duration(days: 5))),
        Task(id: '4', title: 'Water the plants', notes: 'Balcony first, then the living room.', cat: 'Home', due: d, done: true),
      ];
    }
  }

  void change(VoidCallback fn) {
    fn();
    _prefs.setString('tasks', jsonEncode(tasks.map((t) => t.toJson()).toList()));
    _prefs.setString('theme', theme);
    _prefs.setString('defCat', defCat);
    notifyListeners();
  }

  void setPage(NavPage p, {String? category}) => change(() {
        page = p;
        query = '';
        cat = category;
        filter = 'All';
      });

  Task? byId(String id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<Task> visible(bool done) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final q = query.toLowerCase();
    final list = tasks.where((t) {
      if (t.done != done) return false;
      if (q.isNotEmpty && !'${t.title} ${t.notes}'.toLowerCase().contains(q)) return false;
      if (cat != null && t.cat != cat) return false;
      if (done) return true;
      switch (filter) {
        case 'Today':
          return t.due != null && !t.due!.isBefore(today) && !t.due!.isAfter(endToday);
        case 'Upcoming':
          return t.due != null && t.due!.isAfter(endToday);
        case 'High':
          return t.pri == 'High';
        default:
          return true;
      }
    }).toList();
    list.sort((a, b) => (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999)));
    return list;
  }
}

class Scope extends InheritedNotifier<AppState> {
  const Scope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
  static AppState read(BuildContext c) => c.getInheritedWidgetOfExactType<Scope>()!.notifier!;
}

// ───────────────────────── Palette & styles ─────────────────────────

class Pal {
  const Pal(this.bg, this.panel, this.ink, this.yellow, this.orange, this.mute);
  final Color bg, panel, ink, yellow, orange, mute;

  static const light = Pal(Color(0xFFF6E7CF), Color(0xFFFDF0DA), Color(0xFF141414), Color(0xFFFBD92F), Color(0xFFF47B2A), Color(0xFF6B5F4D));
  static const dark = Pal(Color(0xFF1B1812), Color(0xFF262219), Color(0xFFF6E7CF), Color(0xFFC9A91A), Color(0xFFF47B2A), Color(0xFFB3A68E));

  static Pal of(BuildContext c) {
    final s = Scope.of(c);
    final isDark = s.theme == 'dark' || (s.theme == 'system' && MediaQuery.platformBrightnessOf(c) == Brightness.dark);
    return isDark ? dark : light;
  }
}

const fixedInk = Color(0xFF141414); // text on yellow and orange stays dark in both themes

TextStyle mono(Color c, {double size = 14, FontWeight weight = FontWeight.w400}) =>
    GoogleFonts.spaceMono(color: c, fontSize: size, fontWeight: weight);

TextStyle head(Color c, {double size = 16}) =>
    GoogleFonts.spaceGrotesk(color: c, fontSize: size, fontWeight: FontWeight.w700);

String fmtDate(DateTime? d) {
  if (d == null) return 'No date';
  final n = DateTime.now();
  if (d.year == n.year && d.month == n.month && d.day == n.day) return 'Today';
  return '${months[d.month - 1]} ${d.day}';
}

InputDecoration deco(Pal p, {String? hint}) {
  OutlineInputBorder b(Color c, double w) =>
      OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint,
    hintStyle: mono(p.mute),
    isDense: true,
    filled: true,
    fillColor: p.panel,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: b(p.ink, 2),
    enabledBorder: b(p.ink, 2),
    focusedBorder: b(p.orange, 3),
  );
}

// ───────────────────────── Reusable widgets ─────────────────────────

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

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.hi = false});
  final String text;
  final bool hi;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: hi ? p.orange : null, border: Border.all(color: p.ink, width: 1.5)),
      child: Text(text, style: mono(hi ? fixedInk : p.ink, size: 11)),
    );
  }
}

class MetaRow extends StatelessWidget {
  const MetaRow(this.t, {super.key});
  final Task t;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Row(children: [
      Tag(t.pri, hi: t.pri == 'High'),
      Tag(t.cat),
      Text(fmtDate(t.due), style: mono(p.mute, size: 12)),
    ]);
  }
}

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

class Empty extends StatelessWidget {
  const Empty(this.title, this.body, {super.key});
  final String title, body;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: head(p.ink, size: 18)),
        const SizedBox(height: 4),
        Text(body, style: mono(p.mute)),
      ]),
    );
  }
}

// ───────────────────────── App shell ─────────────────────────

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(Scope(state: state, child: const TasklistApp()));
}

class TasklistApp extends StatelessWidget {
  const TasklistApp({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return MaterialApp(
      title: 'Tasklist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: p.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: p.orange, brightness: p == Pal.dark ? Brightness.dark : Brightness.light),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          width: 360,
          backgroundColor: p.ink,
          contentTextStyle: mono(p.bg, weight: FontWeight.w700),
          actionTextColor: p.yellow,
          shape: const RoundedRectangleBorder(),
        ),
      ),
      home: const Shell(),
    );
  }
}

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

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final open = s.tasks.where((t) => !t.done).length;
    final done = s.tasks.length - open;
    return SizedBox(
      width: 196,
      child: Column(children: [
        const SizedBox(height: 16),
        NavItem(Icons.menu, 'Tasks', NavPage.tasks, count: open, top: true),
        NavItem(Icons.search, 'Search', NavPage.search),
        NavItem(Icons.check, 'Completed', NavPage.done, count: done),
        const Spacer(),
        NavItem(Icons.settings_outlined, 'Settings', NavPage.settings, top: true),
        const SizedBox(height: 16),
      ]),
    );
  }
}

class NavItem extends StatelessWidget {
  const NavItem(this.icon, this.label, this.page, {super.key, this.count, this.top = false});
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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: sel ? p.orange : null,
          border: Border(top: top ? BorderSide(color: p.ink) : BorderSide.none, bottom: BorderSide(color: p.ink)),
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Text(label, style: mono(fg, weight: sel ? FontWeight.w700 : FontWeight.w400)),
          const Spacer(),
          if (count != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(border: Border.all(color: fg, width: 1.5)),
              child: Text('$count', style: mono(fg, size: 12)),
            ),
        ]),
      ),
    );
  }
}

// ───────────────────────── Tasks / Completed ─────────────────────────

class TasksPage extends StatefulWidget {
  const TasksPage({super.key, required this.done});
  final bool done;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  late final TextEditingController ctrl;

  @override
  void initState() {
    super.initState();
    ctrl = TextEditingController(text: Scope.read(context).query);
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final list = s.visible(widget.done);
    final title = (widget.done ? 'Completed' : 'Tasks') + (s.cat != null ? ' · ${s.cat}' : '');
    return Column(children: [
      Header(title, children: [
        Row(children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              style: mono(p.ink),
              decoration: deco(p, hint: 'Title or notes'),
              onChanged: (v) => s.change(() => s.query = v),
            ),
          ),
          const SizedBox(width: 12),
          if (widget.done)
            NeoButton('Clear all', danger: true, onTap: () {
              final n = s.tasks.where((t) => t.done).length;
              s.change(() => s.tasks.removeWhere((t) => t.done));
              toast(context, '$n completed tasks deleted');
            })
          else
            NeoButton('New task', primary: true, onTap: () => showTaskForm(context)),
        ]),
        if (!widget.done) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            for (final f in ['All', 'Today', 'Upcoming', 'High'])
              GestureDetector(
                onTap: () => s.change(() => s.filter = f),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: s.filter == f ? p.orange : p.panel,
                      border: Border.all(color: fixedInk, width: 1.5),
                    ),
                    child: Text(f, style: mono(s.filter == f ? fixedInk : p.ink, size: 12, weight: s.filter == f ? FontWeight.w700 : FontWeight.w400)),
                  ),
                ),
              ),
          ]),
        ],
      ]),
      Expanded(
        child: list.isEmpty
            ? Align(
                alignment: Alignment.topLeft,
                child: widget.done
                    ? const Empty('No completed tasks', 'Finished tasks will show up here.')
                    : const Empty('No tasks here', 'Press New task to write one.'),
              )
            : ListView(children: [for (final t in list) TaskRow(t, key: ValueKey(t.id))]),
      ),
    ]);
  }
}

class TaskRow extends StatelessWidget {
  const TaskRow(this.t, {super.key});
  final Task t;

  @override
  Widget build(BuildContext context) {
    final s = Scope.read(context);
    final p = Pal.of(context);
    return InkWell(
      hoverColor: p.yellow.withAlpha(90),
      onTap: () => showTaskPopup(context, t.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tooltip(
            message: t.done ? 'Mark as open' : 'Mark as done',
            child: GestureDetector(
              onTap: () => s.change(() => t.done = !t.done),
              child: Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(color: t.done ? p.orange : p.panel, border: Border.all(color: p.ink, width: 2)),
                child: t.done ? const Icon(Icons.check, size: 16, color: fixedInk) : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                t.title,
                style: head(t.done ? p.mute : p.ink).copyWith(decoration: t.done ? TextDecoration.lineThrough : null),
              ),
              const SizedBox(height: 2),
              MetaRow(t),
            ]),
          ),
          IconButton(
            tooltip: 'Delete task',
            icon: Icon(Icons.close, size: 18, color: p.ink),
            onPressed: () => deleteTask(context, t),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────── Search ─────────────────────────

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final ctrl = TextEditingController();

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final q = ctrl.text.toLowerCase();
    final results = q.isEmpty
        ? <Task>[]
        : s.tasks.where((t) => '${t.title} ${t.notes} ${t.cat}'.toLowerCase().contains(q)).toList();
    return Column(children: [
      Header('Search', children: [
        TextField(
          controller: ctrl,
          style: mono(p.ink),
          decoration: deco(p, hint: 'Title, notes, or category'),
          onChanged: (_) => setState(() {}),
        ),
      ]),
      Expanded(
        child: q.isEmpty
            ? ListView(children: [
                for (final c in categories)
                  InkWell(
                    hoverColor: p.yellow,
                    onTap: () => s.setPage(NavPage.tasks, category: c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
                      child: Row(children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(border: Border.all(color: p.ink, width: 2)),
                          child: Text(c[0], style: mono(p.ink, weight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 14),
                        Text(c, style: mono(p.ink)),
                        const Spacer(),
                        Text('${s.tasks.where((t) => t.cat == c).length} tasks', style: mono(p.mute, size: 12)),
                      ]),
                    ),
                  ),
              ])
            : results.isEmpty
                ? const Align(alignment: Alignment.topLeft, child: Empty('No matches', 'Try a different word.'))
                : ListView(children: [for (final t in results) TaskRow(t, key: ValueKey(t.id))]),
      ),
    ]);
  }
}

// ───────────────────────── Settings ─────────────────────────

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool confirmAll = false;

  Widget line(Pal p, String title, String sub, Widget trailing) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink))),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: mono(p.ink)),
              Text(sub, style: mono(p.mute, size: 12)),
            ]),
          ),
          trailing,
        ]),
      );

  Widget dropdown(Pal p, String value, List<String> items, ValueChanged<String> onChanged) => SizedBox(
        width: 150,
        child: DropdownButtonFormField<String>(
          value: value,
          isDense: true,
          dropdownColor: p.panel,
          style: mono(p.ink),
          decoration: deco(p),
          items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
          onChanged: (v) => onChanged(v!),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final doneCount = s.tasks.where((t) => t.done).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Header('Settings'),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              line(p, 'Appearance', 'System follows Windows', dropdown(p, s.theme, ['system', 'light', 'dark'], (v) => s.change(() => s.theme = v))),
              line(p, 'Default category', 'Used for new tasks', dropdown(p, s.defCat, categories, (v) => s.change(() => s.defCat = v))),
              line(p, 'Delete completed', 'Removes $doneCount tasks', NeoButton('Delete', danger: true, onTap: () {
                s.change(() => s.tasks.removeWhere((t) => t.done));
                toast(context, 'Completed tasks deleted');
              })),
              line(p, 'Delete everything', 'Cannot be undone', NeoButton(confirmAll ? 'Confirm delete' : 'Delete all', danger: true, onTap: () {
                if (confirmAll) {
                  s.change(() => s.tasks.clear());
                  setState(() => confirmAll = false);
                  toast(context, 'All tasks deleted');
                } else {
                  setState(() => confirmAll = true);
                }
              })),
              const SizedBox(height: 16),
              Text('Version 1.0.0 · Windows 10 and 11', style: mono(p.mute, size: 12)),
            ]),
          ),
        ),
      ),
    ]);
  }
}

// ───────────────────────── Actions, popup & form ─────────────────────────

void toast(BuildContext c, String msg, {SnackBarAction? action}) {
  final m = ScaffoldMessenger.of(c);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(msg), action: action, duration: const Duration(seconds: 4)));
}

void deleteTask(BuildContext c, Task t) {
  final s = Scope.read(c);
  final i = s.tasks.indexOf(t);
  s.change(() => s.tasks.remove(t));
  toast(c, 'Task deleted',
      action: SnackBarAction(label: 'Undo', onPressed: () => s.change(() => s.tasks.insert(i.clamp(0, s.tasks.length), t))));
}

Future<void> showTaskPopup(BuildContext c, String id) =>
    showDialog(context: c, barrierColor: const Color(0x8C141414), builder: (_) => TaskPopup(id));

Future<void> showTaskForm(BuildContext c, [Task? t]) =>
    showDialog(context: c, barrierColor: const Color(0x8C141414), builder: (_) => TaskForm(t));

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

class TaskPopup extends StatelessWidget {
  const TaskPopup(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final p = Pal.of(context);
    final t = s.byId(id);
    if (t == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
      });
      return const SizedBox.shrink();
    }
    return DialogFrame(
      title: t.title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MetaRow(t),
        const SizedBox(height: 14),
        Text(t.notes.isEmpty ? 'No notes added.' : t.notes, style: mono(t.notes.isEmpty ? p.mute : p.ink)),
        const SizedBox(height: 18),
        Wrap(spacing: 10, runSpacing: 10, children: [
          NeoButton(t.done ? 'Reopen' : 'Mark done', primary: true, onTap: () => s.change(() => t.done = !t.done)),
          NeoButton('Edit', onTap: () => showTaskForm(context, t)),
          NeoButton('Delete', danger: true, onTap: () {
            Navigator.pop(context);
            deleteTask(context, t);
          }),
          NeoButton('Close', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}

class TaskForm extends StatefulWidget {
  const TaskForm(this.task, {super.key});
  final Task? task;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final key = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.task?.title ?? '');
  late final notes = TextEditingController(text: widget.task?.notes ?? '');
  late String cat = widget.task?.cat ?? Scope.read(context).defCat;
  late String pri = widget.task?.pri ?? 'Normal';
  late DateTime? due = widget.task == null ? DateTime.now() : widget.task!.due;

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  void submit() {
    if (!key.currentState!.validate()) return;
    final s = Scope.read(context);
    final d = due == null ? null : DateTime(due!.year, due!.month, due!.day);
    final t = widget.task;
    if (t == null) {
      s.change(() => s.tasks.add(Task(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: title.text.trim(),
            notes: notes.text.trim(),
            cat: cat,
            pri: pri,
            due: d,
          )));
    } else {
      s.change(() {
        t.title = title.text.trim();
        t.notes = notes.text.trim();
        t.cat = cat;
        t.pri = pri;
        t.due = d;
      });
    }
    Navigator.pop(context);
    toast(context, t == null ? 'Task added' : 'Saved changes');
  }

  Widget labeled(Pal p, String label, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: mono(p.ink, size: 12, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          child,
        ]),
      );

  Widget pick(Pal p, String value, List<String> items, ValueChanged<String> on) => DropdownButtonFormField<String>(
        value: value,
        isDense: true,
        dropdownColor: p.panel,
        style: mono(p.ink),
        decoration: deco(p),
        items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
        onChanged: (v) => setState(() => on(v!)),
      );

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return DialogFrame(
      title: widget.task == null ? 'New task' : 'Edit task',
      child: Form(
        key: key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          labeled(
            p,
            'Title',
            TextFormField(
              controller: title,
              autofocus: true,
              style: mono(p.ink),
              decoration: deco(p),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Add a title' : null,
              onFieldSubmitted: (_) => submit(),
            ),
          ),
          labeled(p, 'Notes', TextFormField(controller: notes, minLines: 3, maxLines: 5, style: mono(p.ink), decoration: deco(p))),
          Row(children: [
            Expanded(child: labeled(p, 'Category', pick(p, cat, categories, (v) => cat = v))),
            const SizedBox(width: 12),
            Expanded(child: labeled(p, 'Priority', pick(p, pri, ['Normal', 'High'], (v) => pri = v))),
          ]),
          labeled(
            p,
            'Due date',
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: due ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => due = d);
              },
              child: InputDecorator(
                decoration: deco(p),
                child: Row(children: [
                  Expanded(child: Text(due == null ? 'No date' : '${months[due!.month - 1]} ${due!.day}, ${due!.year}', style: mono(p.ink))),
                  Icon(Icons.calendar_today_outlined, size: 16, color: p.ink),
                ]),
              ),
            ),
          ),
          Wrap(spacing: 10, children: [
            NeoButton(widget.task == null ? 'Add task' : 'Save changes', primary: true, onTap: submit),
            NeoButton('Cancel', onTap: () => Navigator.pop(context)),
          ]),
        ]),
      ),
    );
  }
}
