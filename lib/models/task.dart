
const categories = ['Work', 'Personal', 'Study', 'Health', 'Home'];

const months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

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
        'done': done ? 1 : 0,
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'].toString(),
        title: j['title'].toString(),
        notes: j['notes'] ?? '',
        cat: j['cat'] ?? 'Work',
        pri: j['pri'] ?? 'Normal',
        due: j['due'] == null
            ? null
            : DateTime.parse(j['due'].toString()),
        done: j['done'] == 1 || j['done'] == true,
      );
}
