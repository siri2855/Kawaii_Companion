import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final List<String> allCategories = [
    "Should do",
    "Top",
    "Personal",
    "Academic",
    "Could do",
    "If I have time",
  ];

  List<String> visibleCategories = [];
  Map<String, Map<String, List<Map<String, dynamic>>>> tasks = {};

  late Box tasksBox;

  @override
  void initState() {
    super.initState();
    tasksBox = Hive.box('tasksBox');
    loadTasks();
  }

  void loadTasks() {
    final storedTasks = tasksBox.get('tasks', defaultValue: {});
    final storedCategories = tasksBox.get(
      'visibleCategories',
      defaultValue: allCategories,
    );

    setState(() {
      visibleCategories = List<String>.from(storedCategories);
      tasks = Map<String, dynamic>.from(storedTasks).map(
        (cat, dates) => MapEntry(
          cat,
          Map<String, List<Map<String, dynamic>>>.from(
            Map<String, dynamic>.from(dates).map(
              (date, taskList) => MapEntry(
                date,
                List<Map<String, dynamic>>.from(
                  List<dynamic>.from(
                    taskList,
                  ).map((t) => Map<String, dynamic>.from(t)),
                ),
              ),
            ),
          ),
        ),
      );
      // Ensure all default categories exist in tasks map
      for (var category in allCategories) {
        tasks.putIfAbsent(category, () => {});
      }
    });
  }

  void saveTasks() {
    tasksBox.put('tasks', tasks);
    tasksBox.put('visibleCategories', visibleCategories);
  }

  void _addCategory() async {
    List<String> options = allCategories
        .where((c) => !visibleCategories.contains(c))
        .toList();

    String? newCategory;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Category'),
        content: options.isNotEmpty
            ? SingleChildScrollView(
                child: Column(
                  children: options
                      .map(
                        (c) => ListTile(
                          title: Text(c),
                          onTap: () {
                            newCategory = c;
                            Navigator.pop(context);
                          },
                        ),
                      )
                      .toList(),
                ),
              )
            : TextField(
                decoration: const InputDecoration(hintText: 'Custom category'),
                onChanged: (value) => newCategory = value.trim(),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (newCategory != null && newCategory!.isNotEmpty) {
      setState(() {
        if (!tasks.containsKey(newCategory)) {
          tasks[newCategory!] = {};
          if (!allCategories.contains(newCategory)) {
            allCategories.add(newCategory!);
          }
        }
        if (!visibleCategories.contains(newCategory)) {
          visibleCategories.add(newCategory!);
        }
      });
      saveTasks();
    }
  }

  void _deleteCategory(String category) {
    setState(() {
      visibleCategories.remove(category);
    });
    saveTasks();
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case "Should do":
        return Colors.pink[100]!;
      case "Top":
        return Colors.blue[100]!;
      case "Personal":
        return Colors.purple[100]!;
      case "Academic":
        return Colors.green[100]!;
      case "Could do":
        return Colors.orange[100]!;
      case "If I have time":
        return Colors.yellow[100]!;
      default:
        return Colors.grey[200]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple[200],
        title: const Text('Tasks'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: visibleCategories.map((category) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: _getCategoryColor(category),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryDetailPage(
                            category: category,
                            tasks: tasks,
                            onUpdate: saveTasks,
                          ),
                        ),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteCategory(category),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCategory,
        backgroundColor: Colors.pink[200],
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= Category Detail Page =================
class CategoryDetailPage extends StatefulWidget {
  final String category;
  final Map<String, Map<String, List<Map<String, dynamic>>>> tasks;
  final VoidCallback onUpdate;

  const CategoryDetailPage({
    super.key,
    required this.category,
    required this.tasks,
    required this.onUpdate,
  });

  @override
  State<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends State<CategoryDetailPage> {
  void _addTask() async {
    TextEditingController controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add task to ${widget.category}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter task here'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              String task = controller.text.trim();
              if (task.isNotEmpty) {
                String today = _getFormattedDate(DateTime.now());
                setState(() {
                  widget.tasks[widget.category]!.putIfAbsent(today, () => []);
                  widget.tasks[widget.category]![today]!.add({
                    "text": task,
                    "done": false,
                  });
                });
                widget.onUpdate();
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _toggleTaskDone(String date, int index) {
    setState(() {
      widget.tasks[widget.category]![date]![index]["done"] =
          !widget.tasks[widget.category]![date]![index]["done"];
    });
    widget.onUpdate();
  }

  void _deleteTask(String date, int index) {
    setState(() {
      widget.tasks[widget.category]![date]!.removeAt(index);
      if (widget.tasks[widget.category]![date]!.isEmpty) {
        widget.tasks[widget.category]!.remove(date);
      }
    });
    widget.onUpdate();
  }

  String _getFormattedDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final categoryTasks = widget.tasks[widget.category]!;
    final dates = categoryTasks.keys.toList();
    dates.sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: Colors.purple[200],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: dates.map((date) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                ...categoryTasks[date]!.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Map<String, dynamic> task = entry.value;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Checkbox(
                      value: task["done"],
                      onChanged: (_) => _toggleTaskDone(date, idx),
                    ),
                    title: Text(
                      task["text"],
                      style: TextStyle(
                        decoration: task["done"]
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteTask(date, idx),
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
            );
          }).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        backgroundColor: Colors.pink[200],
        child: const Icon(Icons.add),
      ),
    );
  }
}
