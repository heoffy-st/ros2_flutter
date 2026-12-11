import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await PlannerStore.create();
  runApp(StudentPlannerApp(store: store));
}

class PlannerStore extends ChangeNotifier {
  PlannerStore(this.prefs);

  final SharedPreferences prefs;
  static const _tasksKey = 'planner_tasks';
  static const _lessonsKey = 'planner_lessons';
  static const _notesKey = 'planner_notes';
  static const _gradesKey = 'planner_grades';
  static const _nameKey = 'planner_name';
  static const _langKey = 'planner_lang';
  static const _darkKey = 'planner_dark';

  List<Map<String, dynamic>> tasks = [];
  List<Map<String, dynamic>> lessons = [];
  List<Map<String, dynamic>> notes = [];
  List<Map<String, dynamic>> grades = [];
  String studentName = '';
  String language = 'ru';
  bool darkMode = true;

  static Future<PlannerStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    final store = PlannerStore(prefs);
    store._load();
    return store;
  }

  List<Map<String, dynamic>> _readList(String key) {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  void _load() {
    tasks = _readList(_tasksKey);
    lessons = _readList(_lessonsKey);
    notes = _readList(_notesKey);
    grades = _readList(_gradesKey);
    studentName = prefs.getString(_nameKey) ?? '';
    language = prefs.getString(_langKey) ?? 'ru';
    darkMode = prefs.getBool(_darkKey) ?? true;
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> value) async {
    await prefs.setString(key, jsonEncode(value));
    notifyListeners();
  }

  Future<void> saveTasks() => _saveList(_tasksKey, tasks);
  Future<void> saveLessons() => _saveList(_lessonsKey, lessons);
  Future<void> saveNotes() => _saveList(_notesKey, notes);
  Future<void> saveGrades() => _saveList(_gradesKey, grades);

  Future<void> setName(String value) async {
    studentName = value.trim();
    await prefs.setString(_nameKey, studentName);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    language = value;
    await prefs.setString(_langKey, value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await prefs.setBool(_darkKey, value);
    notifyListeners();
  }
}

class StudentPlannerApp extends StatelessWidget {
  const StudentPlannerApp({super.key, required this.store});
  final PlannerStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Student Planner',
        themeMode: store.darkMode ? ThemeMode.dark : ThemeMode.light,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: PlannerHome(store: store),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const accent = Color(0xFF9B87F5);
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
        primary: accent,
      ),
      scaffoldBackgroundColor: dark ? const Color(0xFF101018) : const Color(0xFFF6F5FA),
      cardColor: dark ? const Color(0xFF1C1B27) : Colors.white,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }
}

class T {
  static const Map<String, Map<String, String>> values = {
    'ru': {
      'home':'Главная','schedule':'Расписание','tasks':'Задачи','notes':'Заметки','grades':'Оценки','profile':'Профиль',
      'today':'Сегодня','welcome':'Твой учебный день','noTasks':'Нет задач на сегодня','upcoming':'Ближайшие занятия',
      'add':'Добавить','save':'Сохранить','cancel':'Отмена','delete':'Удалить','edit':'Изменить','title':'Название',
      'subject':'Предмет','date':'Дата','time':'Время','room':'Аудитория','description':'Описание','done':'Выполнено',
      'pending':'В процессе','newTask':'Новая задача','newLesson':'Новое занятие','newNote':'Новая заметка','newGrade':'Новая оценка',
      'emptyTasks':'Пока нет задач','emptyLessons':'Расписание пустое','emptyNotes':'Заметок пока нет','emptyGrades':'Оценок пока нет',
      'priority':'Приоритет','low':'Низкий','normal':'Обычный','high':'Высокий','deadline':'Срок выполнения',
      'content':'Текст заметки','grade':'Оценка','student':'Имя студента','language':'Язык','theme':'Тёмная тема',
      'average':'Средний балл','completed':'Завершено','allTasks':'Всего задач','mon':'Пн','tue':'Вт','wed':'Ср','thu':'Чт','fri':'Пт','sat':'Сб','sun':'Вс',
      'selectDay':'День недели','noName':'Студент','confirmDelete':'Удалить запись?'
    },
    'kz': {
      'home':'Басты бет','schedule':'Кесте','tasks':'Тапсырмалар','notes':'Жазбалар','grades':'Бағалар','profile':'Профиль',
      'today':'Бүгін','welcome':'Оқу күнің','noTasks':'Бүгінге тапсырма жоқ','upcoming':'Жақын сабақтар',
      'add':'Қосу','save':'Сақтау','cancel':'Болдырмау','delete':'Жою','edit':'Өзгерту','title':'Атауы',
      'subject':'Пән','date':'Күні','time':'Уақыты','room':'Аудитория','description':'Сипаттама','done':'Орындалды',
      'pending':'Орындалуда','newTask':'Жаңа тапсырма','newLesson':'Жаңа сабақ','newNote':'Жаңа жазба','newGrade':'Жаңа баға',
      'emptyTasks':'Әзірге тапсырма жоқ','emptyLessons':'Кесте бос','emptyNotes':'Жазба жоқ','emptyGrades':'Баға жоқ',
      'priority':'Маңыздылығы','low':'Төмен','normal':'Қалыпты','high':'Жоғары','deadline':'Мерзімі',
      'content':'Жазба мәтіні','grade':'Баға','student':'Студент аты','language':'Тіл','theme':'Қараңғы тақырып',
      'average':'Орташа балл','completed':'Орындалды','allTasks':'Барлық тапсырма','mon':'Дс','tue':'Сс','wed':'Ср','thu':'Бс','fri':'Жм','sat':'Сб','sun':'Жс',
      'selectDay':'Апта күні','noName':'Студент','confirmDelete':'Жазбаны жою керек пе?'
    },
    'en': {
      'home':'Home','schedule':'Schedule','tasks':'Tasks','notes':'Notes','grades':'Grades','profile':'Profile',
      'today':'Today','welcome':'Your study day','noTasks':'No tasks for today','upcoming':'Upcoming classes',
      'add':'Add','save':'Save','cancel':'Cancel','delete':'Delete','edit':'Edit','title':'Title',
      'subject':'Subject','date':'Date','time':'Time','room':'Room','description':'Description','done':'Completed',
      'pending':'In progress','newTask':'New task','newLesson':'New class','newNote':'New note','newGrade':'New grade',
      'emptyTasks':'No tasks yet','emptyLessons':'No schedule yet','emptyNotes':'No notes yet','emptyGrades':'No grades yet',
      'priority':'Priority','low':'Low','normal':'Normal','high':'High','deadline':'Due date',
      'content':'Note text','grade':'Grade','student':'Student name','language':'Language','theme':'Dark theme',
      'average':'Average grade','completed':'Completed','allTasks':'All tasks','mon':'Mon','tue':'Tue','wed':'Wed','thu':'Thu','fri':'Fri','sat':'Sat','sun':'Sun',
      'selectDay':'Weekday','noName':'Student','confirmDelete':'Delete this item?'
    },
  };

  static String of(PlannerStore s, String key) => values[s.language]?[key] ?? values['ru']![key] ?? key;
}

class PlannerHome extends StatefulWidget {
  const PlannerHome({super.key, required this.store});
  final PlannerStore store;

  @override
  State<PlannerHome> createState() => _PlannerHomeState();
}

class _PlannerHomeState extends State<PlannerHome> {
  int index = 0;
  PlannerStore get s => widget.store;
  String tr(String key) => T.of(s, key);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(store: s, onNavigate: (v) => setState(() => index = v)),
      SchedulePage(store: s),
      TasksPage(store: s),
      NotesPage(store: s),
      GradesPage(store: s),
      ProfilePage(store: s),
    ];
    final labels = ['home','schedule','tasks','notes','grades','profile'];
    final icons = [Icons.home_rounded,Icons.calendar_month_rounded,Icons.check_circle_outline,Icons.sticky_note_2_outlined,Icons.school_outlined,Icons.person_outline];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: List.generate(labels.length, (i) => NavigationDestination(
          icon: Icon(icons[i]), label: tr(labels[i]),
        )),
      ),
    );
  }
}

class PageShell extends StatelessWidget {
  const PageShell({super.key, required this.title, required this.child, this.action});
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: action == null ? null : [action!]),
    body: child,
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.store, required this.onNavigate});
  final PlannerStore store;
  final ValueChanged<int> onNavigate;
  String tr(String k) => T.of(store, k);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayTasks = store.tasks.where((e) => e['done'] != true && (e['date'] == null || e['date'] == _date(today))).length;
    final completed = store.tasks.where((e) => e['done'] == true).length;
    final dayLessons = store.lessons.where((e) => e['day'] == today.weekday).toList()
      ..sort((a,b) => (a['time'] as String).compareTo(b['time'] as String));
    return PageShell(title: tr('home'), child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('${tr('today')} • ${_date(today)}', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: 8),
        Text('${tr('welcome')}, ${store.studentName.isEmpty ? tr('noName') : store.studentName}',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _StatCard(title: tr('allTasks'), value: '${store.tasks.length}', icon: Icons.assignment_outlined)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(title: tr('completed'), value: '$completed', icon: Icons.done_all)),
        ]),
        const SizedBox(height: 10),
        _StatCard(title: tr('pending'), value: '$todayTasks', icon: Icons.pending_actions, wide: true),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(tr('upcoming'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          TextButton(onPressed: () => onNavigate(1), child: Text(tr('schedule'))),
        ]),
        if (dayLessons.isEmpty)
          const _EmptyState(icon: Icons.event_busy, text: '—')
        else
          ...dayLessons.take(4).map((e) => Card(child: ListTile(
            leading: CircleAvatar(child: Text(e['time'].toString())),
            title: Text(e['subject'] ?? ''),
            subtitle: Text('${e['title'] ?? ''} • ${e['room'] ?? ''}'),
          ))),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(tr('tasks'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          TextButton(onPressed: () => onNavigate(2), child: Text(tr('add'))),
        ]),
        if (store.tasks.where((e) => e['done'] != true).isEmpty)
          _EmptyState(icon: Icons.task_alt, text: tr('noTasks'))
        else
          ...store.tasks.where((e) => e['done'] != true).take(3).map((e) => Card(
            child: ListTile(leading: const Icon(Icons.circle_outlined), title: Text(e['title'] ?? ''),
              subtitle: Text(e['subject'] ?? '')),
          )),
      ],
    ));
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon, this.wide = false});
  final String title, value;
  final IconData icon;
  final bool wide;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
      const SizedBox(width: 12),
      Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyMedium)),
      Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
    ])),
  );
}

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key, required this.store});
  final PlannerStore store;
  String tr(String k) => T.of(store, k);
  @override
  Widget build(BuildContext context) {
    final dayNames = ['mon','tue','wed','thu','fri','sat','sun'];
    return PageShell(title: tr('schedule'), action: Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(tooltip: 'Импорт из Excel', icon: const Icon(Icons.file_upload_outlined), onPressed: () => _importScheduleExcel(context, store)),
      IconButton(tooltip: 'Экспорт в Excel', icon: const Icon(Icons.file_download_outlined), onPressed: () => _exportScheduleExcel(context, store)),
      IconButton(tooltip: tr('add'), icon: const Icon(Icons.add), onPressed: () => _lessonDialog(context, store)),
    ]), child: ListView(
      padding: const EdgeInsets.all(16),
      children: List.generate(7, (i) {
        final day = i + 1;
        final items = store.lessons.where((e) => e['day'] == day).toList()
          ..sort((a,b) => (a['time'] as String).compareTo(b['time'] as String));
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(tr(dayNames[i]),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
            if (items.isEmpty) Text('—', style: TextStyle(color: Theme.of(context).hintColor))
            else ...items.map((e) => Card(child: ListTile(
              leading: CircleAvatar(child: Text(e['time'] ?? '--:--')),
              title: Text(e['subject'] ?? ''),
              subtitle: Text('${e['title'] ?? ''}  •  ${e['room'] ?? ''}'),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'edit') await _lessonDialog(context, store, item: e);
                  if (v == 'delete') { store.lessons.remove(e); await store.saveLessons(); }
                },
                itemBuilder: (_) => [PopupMenuItem(value:'edit', child: Text(tr('edit'))), PopupMenuItem(value:'delete', child: Text(tr('delete')))],
              ),
            ))),
          ]),
        );
      }),
    ));
  }
}

class TasksPage extends StatelessWidget {
  const TasksPage({super.key, required this.store});
  final PlannerStore store;
  String tr(String k) => T.of(store, k);
  @override
  Widget build(BuildContext context) {
    final sorted = [...store.tasks]..sort((a,b) {
      if (a['done'] == b['done']) return (a['date'] ?? '').compareTo(b['date'] ?? '');
      return a['done'] == true ? 1 : -1;
    });
    return PageShell(title: tr('tasks'), action: IconButton(
      icon: const Icon(Icons.add), onPressed: () => _taskDialog(context, store),
    ), child: sorted.isEmpty ? _EmptyState(icon: Icons.checklist, text: tr('emptyTasks')) : ListView(
      padding: const EdgeInsets.all(12),
      children: sorted.map((e) => Card(child: ListTile(
        leading: Checkbox(value: e['done'] == true, onChanged: (v) async {
          e['done'] = v ?? false; await store.saveTasks();
        }),
        title: Text(e['title'] ?? '', style: TextStyle(decoration: e['done'] == true ? TextDecoration.lineThrough : null)),
        subtitle: Text('${e['subject'] ?? ''}  •  ${e['date'] ?? ''}  •  ${e['priority'] ?? ''}'),
        trailing: PopupMenuButton<String>(
          onSelected: (v) async {
            if (v == 'edit') await _taskDialog(context, store, item: e);
            if (v == 'delete') { store.tasks.remove(e); await store.saveTasks(); }
          },
          itemBuilder: (_) => [PopupMenuItem(value:'edit', child: Text(tr('edit'))), PopupMenuItem(value:'delete', child: Text(tr('delete')))],
        ),
      ))).toList(),
    ));
  }
}

class NotesPage extends StatelessWidget {
  const NotesPage({super.key, required this.store});
  final PlannerStore store;
  String tr(String k) => T.of(store, k);
  @override
  Widget build(BuildContext context) => PageShell(
    title: tr('notes'),
    action: IconButton(icon: const Icon(Icons.add), onPressed: () => _noteDialog(context, store)),
    child: store.notes.isEmpty ? _EmptyState(icon: Icons.sticky_note_2_outlined, text: tr('emptyNotes')) :
      ListView(padding: const EdgeInsets.all(12), children: store.notes.map((e) => Card(
        child: ListTile(
          title: Text(e['title'] ?? ''),
          subtitle: Text(e['content'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () => _noteDialog(context, store, item: e),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { store.notes.remove(e); await store.saveNotes(); }),
        ),
      )).toList()),
  );
}

class GradesPage extends StatelessWidget {
  const GradesPage({super.key, required this.store});
  final PlannerStore store;
  String tr(String k) => T.of(store, k);
  @override
  Widget build(BuildContext context) {
    final nums = store.grades.map((e) => (e['grade'] as num).toDouble()).toList();
    final avg = nums.isEmpty ? 0.0 : nums.reduce((a,b) => a+b) / nums.length;
    return PageShell(title: tr('grades'), action: IconButton(icon: const Icon(Icons.add),
      onPressed: () => _gradeDialog(context, store)), child: Column(children: [
        Card(margin: const EdgeInsets.all(16), child: Padding(padding: const EdgeInsets.all(20), child: Row(
          children: [Expanded(child: Text(tr('average'))), Text(nums.isEmpty ? '—' : avg.toStringAsFixed(2),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary))],
        ))),
        Expanded(child: store.grades.isEmpty ? _EmptyState(icon: Icons.school_outlined, text: tr('emptyGrades')) :
          ListView(padding: const EdgeInsets.symmetric(horizontal: 12), children: store.grades.map((e) => Card(child: ListTile(
            title: Text(e['subject'] ?? ''), subtitle: Text(e['date'] ?? ''),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${e['grade']}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { store.grades.remove(e); await store.saveGrades(); }),
            ]),
          ))).toList()),
        ),
      ]),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final PlannerStore store;
  String tr(String k) => T.of(store, k);
  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(text: store.studentName);
    return PageShell(title: tr('profile'), child: ListView(padding: const EdgeInsets.all(18), children: [
      Center(child: CircleAvatar(radius: 42, backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(Icons.person, size: 42, color: Theme.of(context).colorScheme.primary))),
      const SizedBox(height: 24),
      Text(tr('student')),
      const SizedBox(height: 8),
      TextField(controller: controller, decoration: InputDecoration(hintText: tr('noName')),
        onSubmitted: store.setName),
      Align(alignment: Alignment.centerRight, child: FilledButton(
        onPressed: () => store.setName(controller.text), child: Text(tr('save')))),
      const Divider(height: 32),
      Text(tr('language'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value:'ru', label: Text('RU')),
          ButtonSegment(value:'kz', label: Text('KZ')),
          ButtonSegment(value:'en', label: Text('EN')),
        ],
        selected: {store.language},
        onSelectionChanged: (v) => store.setLanguage(v.first),
      ),
      const SizedBox(height: 18),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(tr('theme')),
        value: store.darkMode,
        onChanged: store.setDarkMode,
      ),
      const Divider(height: 32),
      ListTile(leading: const Icon(Icons.info_outline), title: const Text('Student Planner'), subtitle: const Text('Version 1.0.0 • Offline mode')),
    ]));
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 42, color: Theme.of(context).hintColor),
      const SizedBox(height: 12),
      Text(text, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor)),
    ]),
  ));
}

String _date(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

Future<void> _taskDialog(BuildContext context, PlannerStore store, {Map<String,dynamic>? item}) async {
  final title = TextEditingController(text: item?['title'] ?? '');
  final subject = TextEditingController(text: item?['subject'] ?? '');
  DateTime date = DateTime.tryParse(item?['date'] ?? '') ?? DateTime.now();
  String priority = item?['priority'] ?? 'normal';
  final t = (String k) => T.of(store,k);
  await showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx,set) => AlertDialog(
    title: Text(item == null ? t('newTask') : t('edit')),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: title, decoration: InputDecoration(labelText: t('title'))),
      const SizedBox(height: 10),
      TextField(controller: subject, decoration: InputDecoration(labelText: t('subject'))),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: priority, decoration: InputDecoration(labelText: t('priority')),
        items: ['low','normal','high'].map((v) => DropdownMenuItem(value:v, child: Text(t(v)))).toList(),
        onChanged: (v) => set(() => priority = v ?? 'normal')),
      const SizedBox(height: 10),
      ListTile(contentPadding: EdgeInsets.zero, title: Text(t('deadline')), subtitle: Text(_date(date)),
        trailing: const Icon(Icons.calendar_today), onTap: () async {
          final picked = await showDatePicker(context: ctx, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (picked != null) set(() => date = picked);
        }),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('cancel'))),
      FilledButton(onPressed: () async {
        if (title.text.trim().isEmpty) return;
        final data = {'title':title.text.trim(),'subject':subject.text.trim(),'date':_date(date),'priority':priority,'done':item?['done'] ?? false};
        if (item == null) { store.tasks.add(data); } else { item..clear()..addAll(data); }
        await store.saveTasks(); if (ctx.mounted) Navigator.pop(ctx);
      }, child: Text(t('save'))),
    ],
  )));
}

Future<void> _lessonDialog(BuildContext context, PlannerStore store, {Map<String,dynamic>? item}) async {
  final subject = TextEditingController(text: item?['subject'] ?? '');
  final title = TextEditingController(text: item?['title'] ?? '');
  final room = TextEditingController(text: item?['room'] ?? '');
  int day = item?['day'] ?? 1;
  TimeOfDay time = _parseTime(item?['time'] ?? '09:00');
  final t = (String k) => T.of(store,k);
  await showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx,set) => AlertDialog(
    title: Text(item == null ? t('newLesson') : t('edit')),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: subject, decoration: InputDecoration(labelText: t('subject'))),
      const SizedBox(height: 10),
      TextField(controller: title, decoration: InputDecoration(labelText: t('title'))),
      const SizedBox(height: 10),
      TextField(controller: room, decoration: InputDecoration(labelText: t('room'))),
      const SizedBox(height: 10),
      DropdownButtonFormField<int>(value: day, decoration: InputDecoration(labelText: t('selectDay')),
        items: List.generate(7, (i) => DropdownMenuItem(value:i+1, child: Text(t(['mon','tue','wed','thu','fri','sat','sun'][i])))),
        onChanged: (v) => set(() => day = v ?? 1)),
      ListTile(contentPadding: EdgeInsets.zero, title: Text(t('time')), subtitle: Text(time.format(ctx)),
        trailing: const Icon(Icons.access_time), onTap: () async {
          final picked = await showTimePicker(context: ctx, initialTime: time);
          if (picked != null) set(() => time = picked);
        }),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('cancel'))),
      FilledButton(onPressed: () async {
        if (subject.text.trim().isEmpty) return;
        final data = {'subject':subject.text.trim(),'title':title.text.trim(),'room':room.text.trim(),'day':day,'time':'${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}'};
        if (item == null) { store.lessons.add(data); } else { item..clear()..addAll(data); }
        await store.saveLessons(); if (ctx.mounted) Navigator.pop(ctx);
      }, child: Text(t('save'))),
    ],
  )));
}

// Excel format: Предмет | Название занятия | Аудитория | День недели | Время.
const _excelHeaders = ['Предмет', 'Название занятия', 'Аудитория', 'День недели', 'Время'];

String _textSpanContent(dynamic span) {
  final own = span.text ?? '';
  final children = span.children?.map(_textSpanContent).join() ?? '';
  return '$own$children';
}

// excel 4.x stores cell contents in typed CellValue objects. Calling
// toString() on those objects returns their type, not the actual cell text.
String _cellText(Data? cell) {
  final value = cell?.value;
  if (value == null) return '';
  return switch (value) {
    TextCellValue() => _textSpanContent(value.value).trim(),
    IntCellValue() => value.value.toString(),
    DoubleCellValue() => value.value.toString(),
    BoolCellValue() => value.value ? 'true' : 'false',
    DateCellValue() => '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')}.${value.year}',
    TimeCellValue() => '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
    DateTimeCellValue() => '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
    FormulaCellValue() => value.formula,
    _ => value.toString(),
  };
}

String _normalHeader(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-zа-яё0-9]'), '');

int? _excelDay(String value) {
  final v = _normalHeader(value);
  final numeric = int.tryParse(v);
  if (numeric != null && numeric >= 1 && numeric <= 7) return numeric;
  const aliases = {
    'пн':1, 'понедельник':1, 'mon':1, 'monday':1, 'дс':1,
    'вт':2, 'вторник':2, 'tue':2, 'tuesday':2, 'сс':2,
    'ср':3, 'среда':3, 'wed':3, 'wednesday':3,
    'чт':4, 'четверг':4, 'thu':4, 'thursday':4, 'бс':4,
    'пт':5, 'пятница':5, 'fri':5, 'friday':5, 'жм':5,
    'сб':6, 'суббота':6, 'sat':6, 'saturday':6,
    'вс':7, 'воскресенье':7, 'sun':7, 'sunday':7,
  };
  return aliases[v];
}

Future<void> _importScheduleExcel(BuildContext context, PlannerStore store) async {
  try {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true,
    );
    if (picked == null) return;
    final file = picked.files.single;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Файл выбран, но Android не передал его содержимое. Выберите .xlsx ещё раз.');
    }

    final workbook = Excel.decodeBytes(bytes);
    if (workbook.tables.isEmpty) throw Exception('В Excel-файле нет листов.');

    // Find the sheet and header row by column names instead of assuming that
    // the first worksheet and its first row contain the schedule.
    Sheet? scheduleSheet;
    int headerRowIndex = -1;
    int subjectCol = -1, titleCol = -1, roomCol = -1, dayCol = -1, timeCol = -1;
    for (final candidate in workbook.tables.values) {
      final rows = candidate.rows;
      final scanLimit = rows.length < 15 ? rows.length : 15;
      for (var r = 0; r < scanLimit; r++) {
        final header = rows[r].map((c) => _normalHeader(_cellText(c))).toList();
        int findColumn(List<String> names) => header.indexWhere(
          (h) => names.any((name) => h == _normalHeader(name)),
        );
        final sc = findColumn(['Предмет', 'Дисциплина', 'Subject']);
        final tc = findColumn(['Название занятия', 'Занятие', 'Тип занятия', 'Вид занятия', 'Тема', 'Название', 'Title']);
        final rc = findColumn(['Аудитория', 'Кабинет', 'Аудитория/кабинет', 'Room']);
        final dc = findColumn(['День недели', 'День', 'Day']);
        final tm = findColumn(['Время', 'Начало', 'Время начала', 'Time']);
        if (sc >= 0 && tc >= 0 && dc >= 0 && tm >= 0) {
          scheduleSheet = candidate;
          headerRowIndex = r;
          subjectCol = sc;
          titleCol = tc;
          roomCol = rc;
          dayCol = dc;
          timeCol = tm;
          break;
        }
      }
      if (scheduleSheet != null) break;
    }

    if (scheduleSheet == null) {
      final sheetNames = workbook.tables.keys.join(', ');
      throw Exception('Не найдена таблица расписания. Нужны столбцы: Предмет, Название занятия, День недели, Время. Листы файла: $sheetNames');
    }

    final imported = <Map<String, dynamic>>[];
    final errors = <String>[];
    final rows = scheduleSheet.rows;
    for (var i = headerRowIndex + 1; i < rows.length; i++) {
      final row = rows[i];
      String value(int index) => index >= 0 && index < row.length ? _cellText(row[index]) : '';
      final subject = value(subjectCol);
      final title = value(titleCol);
      final room = value(roomCol);
      final dayText = value(dayCol);
      final timeText = value(timeCol);
      if ([subject, title, room, dayText, timeText].every((v) => v.trim().isEmpty)) continue;

      final day = _excelDay(dayText);
      final timeMatch = RegExp(r'(\d{1,2})\s*[:.]\s*(\d{2})').firstMatch(timeText);
      int? hour = timeMatch == null ? null : int.tryParse(timeMatch.group(1)!);
      int? minute = timeMatch == null ? null : int.tryParse(timeMatch.group(2)!);
      // Excel sometimes stores time as a fraction of a day, e.g. 0.375 = 09:00.
      if (hour == null && timeText.isNotEmpty) {
        final numericTime = double.tryParse(timeText.replaceAll(',', '.'));
        if (numericTime != null && numericTime >= 0 && numericTime < 1) {
          final totalMinutes = (numericTime * 24 * 60).round();
          hour = totalMinutes ~/ 60;
          minute = totalMinutes % 60;
        }
      }
      if (subject.isEmpty || title.isEmpty || day == null || hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
        errors.add('Строка ${i + 1}: проверьте предмет, название, день и время.');
        continue;
      }
      imported.add({
        'subject': subject,
        'title': title,
        'room': room,
        'day': day,
        'time': '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
      });
    }

    if (imported.isEmpty) {
      throw Exception(errors.isEmpty
        ? 'В выбранном листе не найдено занятий. Проверьте заполненные строки.'
        : 'Не удалось импортировать строки:\n${errors.take(5).join('\n')}');
    }
    if (!context.mounted) return;

    final preview = imported.take(8).map((e) =>
      '${e['subject']} — ${e['title']} • ${['Пн','Вт','Ср','Чт','Пт','Сб','Вс'][e['day'] - 1]} ${e['time']}'
    ).join('\n');
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Импорт расписания'),
        content: SingleChildScrollView(child: Text(
          'Файл: ${file.name}\nНайдено занятий: ${imported.length}\nОшибочных строк: ${errors.length}\n\n$preview${imported.length > 8 ? '\n…и ещё ${imported.length - 8}' : ''}\n\nСовпадающие занятия будут пропущены.'
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Импортировать')),
        ],
      ),
    );
    if (accepted != true) return;

    var added = 0, duplicates = 0;
    for (final lesson in imported) {
      final duplicate = store.lessons.any((e) =>
        e['subject'] == lesson['subject'] && e['title'] == lesson['title'] &&
        e['day'] == lesson['day'] && e['time'] == lesson['time']);
      if (duplicate) {
        duplicates++;
      } else {
        store.lessons.add(lesson);
        added++;
      }
    }
    await store.saveLessons();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        'Импорт завершён. Добавлено: $added • Повторов: $duplicates • Ошибок: ${errors.length}'
      )));
    }
  } catch (e, stack) {
    debugPrint('Schedule Excel import failed: $e\n$stack');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Ошибка импорта: $e'),
        duration: const Duration(seconds: 8),
      ));
    }
  }
}

Future<void> _exportScheduleExcel(BuildContext context, PlannerStore store) async {
  try {
    final excel = Excel.createExcel();
    final sheet = excel['Расписание'];
    sheet.appendRow(_excelHeaders.map((v) => TextCellValue(v)).toList());
    const days = ['Понедельник','Вторник','Среда','Четверг','Пятница','Суббота','Воскресенье'];
    final sorted = [...store.lessons]..sort((a,b) {
      final dayCompare = (a['day'] as int).compareTo(b['day'] as int);
      return dayCompare != 0 ? dayCompare : (a['time'] as String).compareTo(b['time'] as String);
    });
    for (final e in sorted) {
      final day = (e['day'] as int?) ?? 1;
      sheet.appendRow([
        TextCellValue('${e['subject'] ?? ''}'), TextCellValue('${e['title'] ?? ''}'),
        TextCellValue('${e['room'] ?? ''}'), TextCellValue(days[(day-1).clamp(0,6).toInt()]),
        TextCellValue('${e['time'] ?? ''}'),
      ]);
    }
    final guide = excel['Инструкция'];
    guide.appendRow([TextCellValue('Как заполнять шаблон')]);
    guide.appendRow([TextCellValue('Предмет'), TextCellValue('Например: Базы данных')]);
    guide.appendRow([TextCellValue('Название занятия'), TextCellValue('Например: Лекция или Практическая работа')]);
    guide.appendRow([TextCellValue('Аудитория'), TextCellValue('Например: 305')]);
    guide.appendRow([TextCellValue('День недели'), TextCellValue('Понедельник–Воскресенье или 1–7')]);
    guide.appendRow([TextCellValue('Время'), TextCellValue('Формат ЧЧ:ММ, например 09:00')]);
    final bytes = excel.encode();
    if (bytes == null) throw Exception('Не удалось сформировать Excel-файл.');
    final saved = await FilePicker.platform.saveFile(
      dialogTitle: 'Сохранить расписание', fileName: 'StudentPlanner_Расписание.xlsx',
      type: FileType.custom, allowedExtensions: ['xlsx'], bytes: Uint8List.fromList(bytes),
    );
    if (saved != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel-файл сохранён.')));
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка экспорта: $e')));
  }
}

TimeOfDay _parseTime(String value) {
  final parts = value.split(':');
  return TimeOfDay(hour: int.tryParse(parts[0]) ?? 9, minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0);
}

Future<void> _noteDialog(BuildContext context, PlannerStore store, {Map<String,dynamic>? item}) async {
  final title = TextEditingController(text: item?['title'] ?? '');
  final content = TextEditingController(text: item?['content'] ?? '');
  final t = (String k) => T.of(store,k);
  await showDialog(context: context, builder: (ctx) => AlertDialog(
    title: Text(item == null ? t('newNote') : t('edit')),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: title, decoration: InputDecoration(labelText: t('title'))),
      const SizedBox(height: 10),
      TextField(controller: content, minLines: 4, maxLines: 7, decoration: InputDecoration(labelText: t('content'))),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('cancel'))),
      FilledButton(onPressed: () async {
        if (title.text.trim().isEmpty) return;
        final data = {'title':title.text.trim(),'content':content.text.trim()};
        if (item == null) { store.notes.add(data); } else { item..clear()..addAll(data); }
        await store.saveNotes(); if (ctx.mounted) Navigator.pop(ctx);
      }, child: Text(t('save'))),
    ],
  ));
}

Future<void> _gradeDialog(BuildContext context, PlannerStore store) async {
  final subject = TextEditingController();
  final grade = TextEditingController();
  final t = (String k) => T.of(store,k);
  await showDialog(context: context, builder: (ctx) => AlertDialog(
    title: Text(t('newGrade')),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: subject, decoration: InputDecoration(labelText: t('subject'))),
      const SizedBox(height: 10),
      TextField(controller: grade, keyboardType: const TextInputType.numberWithOptions(decimal:true),
        decoration: InputDecoration(labelText: t('grade'), hintText: '0–100')),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('cancel'))),
      FilledButton(onPressed: () async {
        final value = double.tryParse(grade.text.replaceAll(',', '.'));
        if (subject.text.trim().isEmpty || value == null || value < 0 || value > 100) return;
        store.grades.add({'subject':subject.text.trim(),'grade':value,'date':_date(DateTime.now())});
        await store.saveGrades(); if (ctx.mounted) Navigator.pop(ctx);
      }, child: Text(t('save'))),
    ],
  ));
}
