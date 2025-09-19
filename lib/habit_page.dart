import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class MonthlyHabitsPage extends StatefulWidget {
  const MonthlyHabitsPage({super.key});

  @override
  MonthlyHabitsPageState createState() => MonthlyHabitsPageState();
}

enum CalendarView { month, week }

class MonthlyHabitsPageState extends State<MonthlyHabitsPage> {
  List<Habit> habits = [];
  DateTime selectedMonth = DateTime.now();
  DateTime selectedDay = DateTime.now();
  CalendarView currentView = CalendarView.month;

  final List<Color> pastelColors = [
    const Color(0xFFFFC1CC),
    const Color(0xFFFFF5BA),
    const Color(0xFFC1FFD7),
    const Color(0xFFC1D4FF),
    const Color(0xFFEAC1FF),
  ];

  late Box habitsBox;

  @override
  void initState() {
    super.initState();
    habitsBox = Hive.box('habitsBox');
    loadHabits();
  }

  void loadHabits() {
    final storedHabits = habitsBox.get('habits', defaultValue: []);
    setState(() {
      habits = (storedHabits as List)
          .map((h) => Habit.fromMap(Map<String, dynamic>.from(h as Map)))
          .toList();
    });
  }

  void saveHabits() {
    habitsBox.put('habits', habits.map((h) => h.toMap()).toList());
  }

  int get daysInMonth =>
      DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;

  Color getHabitColor(int index) => pastelColors[index % pastelColors.length];

  // MARK DONE DIALOG
  void markDoneDialog(Habit habit, DateTime day) {
    String note = habit.notes[DateFormat('yyyy-MM-dd').format(day)] ?? '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Habit'),
        content: TextField(
          onChanged: (val) => note = val,
          decoration: InputDecoration(
            labelText: 'Optional Note',
            hintText: habit.notes[DateFormat('yyyy-MM-dd').format(day)] ?? '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                habit.markDone(day);
                if (note.isNotEmpty) habit.addNote(day, note);
              });
              saveHabits();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // BUILD SINGLE DAY CELL
  Widget buildDayCell(DateTime day) {
    return Column(
      children: habits.map((habit) {
        int index = habits.indexOf(habit);
        return HabitBox(
          habit: habit,
          day: day,
          color: getHabitColor(index),
          onTap: () => markDoneDialog(habit, day),
        );
      }).toList(),
    );
  }

  // BUILD DAY CARD
  Widget buildDayCard(DateTime day) {
    bool isToday =
        day.year == DateTime.now().year &&
        day.month == DateTime.now().month &&
        day.day == DateTime.now().day;

    return Card(
      margin: const EdgeInsets.all(1),
      shape: isToday
          ? RoundedRectangleBorder(
              side: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
              borderRadius: BorderRadius.circular(6),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Column(
          children: [
            Text(
              DateFormat('d').format(day),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isToday ? Colors.deepPurpleAccent : Colors.black,
              ),
            ),
            buildDayCell(day),
          ],
        ),
      ),
    );
  }

  // CALENDAR DAYS
  List<DateTime> getCalendarDays() {
    if (currentView == CalendarView.month) {
      return List.generate(
        daysInMonth,
        (i) => DateTime(selectedMonth.year, selectedMonth.month, i + 1),
      );
    } else {
      return List.generate(7, (i) => selectedDay.add(Duration(days: i - 3)));
    }
  }

  // MONTHLY SUMMARY
  Widget buildMonthlySummary() {
    if (habits.isEmpty) return const SizedBox();

    return Column(
      children: habits.map((habit) {
        int completedDays = 0;
        for (int i = 1; i <= daysInMonth; i++) {
          DateTime day = DateTime(selectedMonth.year, selectedMonth.month, i);
          if (habit.isDone(day)) completedDays++;
        }
        double progress = completedDays / daysInMonth;
        int index = habits.indexOf(habit);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                habit.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation(getHabitColor(index)),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$completedDays/$daysInMonth days',
                style: TextStyle(fontSize: 10, color: Colors.grey[700]),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // VIEW TOGGLE
  Widget buildViewToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('Month'),
          selected: currentView == CalendarView.month,
          onSelected: (_) => setState(() => currentView = CalendarView.month),
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          label: const Text('Week'),
          selected: currentView == CalendarView.week,
          onSelected: (_) => setState(() => currentView = CalendarView.week),
        ),
      ],
    );
  }

  // ADD HABIT
  void showAddHabitDialog() {
    String habitName = '';
    String frequency = 'Daily';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Habit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (value) => habitName = value,
              decoration: const InputDecoration(labelText: 'Habit Name'),
            ),
            DropdownButton<String>(
              value: frequency,
              items: [
                'Daily',
                'Weekly',
                'Monthly',
              ].map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => frequency = val);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (habitName.isNotEmpty) {
                setState(() {
                  habits.add(Habit(name: habitName, frequency: frequency));
                });
                saveHabits();
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // MONTH NAVIGATION
  void changeMonth(int offset) {
    setState(() {
      selectedMonth = DateTime(
        selectedMonth.year,
        selectedMonth.month + offset,
        1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final calendarDays = getCalendarDays();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Habits'),
        backgroundColor: const Color(0xFFD8BFD8),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => changeMonth(-1),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: () => changeMonth(1),
          ),
        ],
      ),
      body: habits.isEmpty
          ? const Center(child: Text('No habits yet. Tap + to add one!'))
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  buildViewToggle(),
                  buildMonthlySummary(),
                  const SizedBox(height: 8),
                  GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          childAspectRatio: 0.65,
                        ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: calendarDays.length,
                    itemBuilder: (context, index) =>
                        buildDayCard(calendarDays[index]),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddHabitDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// HABIT BOX
class HabitBox extends StatelessWidget {
  final Habit habit;
  final DateTime day;
  final Color color;
  final VoidCallback onTap;

  const HabitBox({
    super.key,
    required this.habit,
    required this.day,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    bool done = habit.isDone(day);

    List<Widget> streakDots = [];
    for (int i = 4; i >= 0; i--) {
      DateTime checkDay = day.subtract(Duration(days: i));
      streakDots.add(
        Container(
          width: 4,
          height: 4,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: habit.isDone(checkDay) ? color : Colors.grey[300],
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 1),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
        decoration: BoxDecoration(
          color: done ? color : Colors.grey[200],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              habit.name,
              style: const TextStyle(fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
            Row(children: streakDots),
          ],
        ),
      ),
    );
  }
}

// HABIT MODEL
class Habit {
  String name;
  String frequency;
  int streak = 0;
  Map<String, bool> doneDates = {}; // Hive-friendly
  Map<String, String> notes = {};

  Habit({required this.name, this.frequency = 'Daily'});

  Map<String, dynamic> toMap() => {
    'name': name,
    'frequency': frequency,
    'streak': streak,
    'doneDates': doneDates,
    'notes': notes,
  };

  factory Habit.fromMap(Map<String, dynamic> map) =>
      Habit(name: map['name'], frequency: map['frequency'])
        ..streak = map['streak'] ?? 0
        ..doneDates = Map<String, bool>.from(map['doneDates'] ?? {})
        ..notes = Map<String, String>.from(map['notes'] ?? {});

  void markDone(DateTime date) {
    String day = DateFormat('yyyy-MM-dd').format(date);
    doneDates[day] = true;
    streak++;
  }

  bool isDone(DateTime date) {
    String day = DateFormat('yyyy-MM-dd').format(date);
    return doneDates[day] ?? false;
  }

  void addNote(DateTime date, String note) {
    String day = DateFormat('yyyy-MM-dd').format(date);
    notes[day] = note;
  }
}
