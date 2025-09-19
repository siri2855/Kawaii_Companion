import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage>
    with SingleTickerProviderStateMixin {
  String _chartType = "Bar"; // global toggle
  late TabController _tabController;

  final List<Color> pastelColors = [
    Color(0xFFFFC1CC), // pastel pink
    Color(0xFFB5EAD7), // pastel green
    Color(0xFFC7CEEA), // pastel lavender
    Color(0xFFFFDAC1), // pastel peach
    Color(0xFFE2F0CB), // pastel mint
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  // ----------------- HIVE DATA HELPERS -----------------
  Map<String, int> getTasksCountPerDay() {
    final box = Hive.box('tasksBox');
    Map tasks = box.get('tasks', defaultValue: {});
    Map<String, int> counts = {};
    tasks.forEach((category, dateMap) {
      Map dates = Map<String, dynamic>.from(dateMap);
      dates.forEach((date, taskList) {
        counts[date] = (counts[date] ?? 0) + (taskList as List).length;
      });
    });
    return counts;
  }

  Map<String, int> getHabitsCompletion() {
    final box = Hive.box('habitsBox');
    List habits = box.get('habits', defaultValue: []);
    int done = 0;
    int remaining = 0;
    DateTime now = DateTime.now();
    int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    for (var h in habits) {
      Map habit = Map<String, dynamic>.from(h);
      Map doneDates = Map<String, dynamic>.from(habit['doneDates'] ?? {});
      done += doneDates.length;
      remaining += daysInMonth - doneDates.length;
    }
    return {"done": done, "remaining": remaining};
  }

  Map<String, int> getMoodCounts() {
    final box = Hive.box('moodsBox');
    Map moods = Map<String, dynamic>.from(box.get('moods', defaultValue: {}));
    Map<String, int> counts = {};
    moods.forEach((k, v) => counts[k] = 1); // simple count
    return counts;
  }

  // ----------------- BUILD CHARTS -----------------
  Widget _buildChart(Map<String, double> data) {
    if (_chartType == "Pie") {
      return PieChart(
        PieChartData(
          sections: data.entries
              .map(
                (e) => PieChartSectionData(
                  value: e.value,
                  title: "${e.key}: ${e.value.toInt()}",
                  color:
                      pastelColors[data.keys.toList().indexOf(e.key) %
                          pastelColors.length],
                  radius: 50,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              )
              .toList(),
        ),
      );
    } else if (_chartType == "Bar") {
      return BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(show: false),
          barGroups: data.entries
              .map(
                (e) => BarChartGroupData(
                  x: data.keys.toList().indexOf(e.key),
                  barRods: [
                    BarChartRodData(
                      toY: e.value,
                      color:
                          pastelColors[data.keys.toList().indexOf(e.key) %
                              pastelColors.length],
                      width: 20,
                    ),
                  ],
                ),
              )
              .toList(),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipPadding: const EdgeInsets.all(6),
              tooltipRoundedRadius: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                String label = data.keys.elementAt(group.x.toInt());
                return BarTooltipItem(
                  "$label: ${rod.toY.toInt()}",
                  const TextStyle(color: Colors.white),
                );
              },
            ),
          ),
        ),
      );
    } else {
      return LineChart(
        LineChartData(
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: data.entries
                  .map(
                    (e) => FlSpot(
                      data.keys.toList().indexOf(e.key).toDouble(),
                      e.value,
                    ),
                  )
                  .toList(),
              color: Colors.purple,
              isCurved: true,
              barWidth: 3,
            ),
          ],
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              tooltipRoundedRadius: 8,
              tooltipPadding: const EdgeInsets.all(6),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((t) {
                  String label = data.keys.elementAt(t.x.toInt());
                  return LineTooltipItem(
                    "$label: ${t.y.toInt()}",
                    const TextStyle(color: Colors.white),
                  );
                }).toList();
              },
            ),
          ),
        ),
      );
    }
  }

  Widget _buildAnalyticsCard(String title, Map<String, double> data) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(height: 200, child: _buildChart(data)),
            if (data.values.every((v) => v == 0))
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  "No data yet. Add tasks, habits or moods to see insights here.",
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Map<String, double> _buildData(String period) {
    // TASKS
    final taskCounts = getTasksCountPerDay();
    int tasksCount = taskCounts.values.fold(0, (sum, v) => sum + v);

    // HABITS
    final habitsCompletion = getHabitsCompletion();
    int habitsDone = habitsCompletion['done']!.toInt();
    int habitsRemaining = habitsCompletion['remaining']!.toInt();

    // MOODS
    final moodCounts = getMoodCounts();
    int moodsCount = moodCounts.values.fold(0, (sum, v) => sum + v);

    return {
      "Tasks": tasksCount.toDouble(),
      "Habits Done": habitsDone.toDouble(),
      "Habits Remaining": habitsRemaining.toDouble(),
      "Moods": moodsCount.toDouble(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Analytics"),
        backgroundColor: const Color(0xFFC7CEEA),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Daily"),
            Tab(text: "Weekly"),
            Tab(text: "Monthly"),
          ],
        ),
      ),
      body: Column(
        children: [
          // Toggle chart type
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ToggleButtons(
              isSelected: [
                _chartType == "Bar",
                _chartType == "Pie",
                _chartType == "Line",
              ],
              onPressed: (index) {
                setState(() {
                  _chartType = ["Bar", "Pie", "Line"][index];
                });
              },
              borderRadius: BorderRadius.circular(12),
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Bar"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Pie"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Line"),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAnalyticsScroll("Daily"),
                _buildAnalyticsScroll("Weekly"),
                _buildAnalyticsScroll("Monthly"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsScroll(String period) {
    final data = _buildData(period);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(children: [_buildAnalyticsCard("$period Analytics", data)]),
    );
  }
}
