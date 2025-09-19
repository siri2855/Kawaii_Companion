import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class MoodUI extends StatefulWidget {
  const MoodUI({super.key});

  @override
  State<MoodUI> createState() => _MoodUIState();
}

class Mood {
  String emoji;
  String note;
  Mood({required this.emoji, this.note = ''});

  Map<String, dynamic> toMap() => {'emoji': emoji, 'note': note};

  factory Mood.fromMap(Map<String, dynamic> map) =>
      Mood(emoji: map['emoji'], note: map['note'] ?? '');
}

class _MoodUIState extends State<MoodUI> {
  final List<String> _emojis = [
    "😀",
    "😢",
    "😡",
    "😴",
    "😍",
    "😎",
    "🤔",
    "🥳",
    "😇",
    "🤯",
    "😕",
    "😁",
  ];

  Map<String, Mood> _moods = {}; // Hive-friendly: key = 'yyyy-MM-dd'
  late Box moodsBox;

  @override
  void initState() {
    super.initState();
    moodsBox = Hive.box('moodsBox');
    loadMoods();
  }

  void loadMoods() {
    final storedMoods = moodsBox.get('moods', defaultValue: {});
    setState(() {
      _moods = Map<String, dynamic>.from(storedMoods).map(
        (key, value) =>
            MapEntry(key, Mood.fromMap(Map<String, dynamic>.from(value))),
      );
    });
  }

  void saveMoods() {
    moodsBox.put(
      'moods',
      _moods.map((key, mood) => MapEntry(key, mood.toMap())),
    );
  }

  void _openMoodDialog(BuildContext context, DateTime date) {
    String? selectedEmoji = _moods[dateKey(date)]?.emoji;
    String? note = _moods[dateKey(date)]?.note;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: Text("Mood for ${date.day}/${date.month}/${date.year}"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 10,
                    children: _emojis.map((emoji) {
                      return GestureDetector(
                        onTap: () =>
                            setStateDialog(() => selectedEmoji = emoji),
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selectedEmoji == emoji
                                ? Colors.blue[100]
                                : Colors.transparent,
                          ),
                          child: Text(emoji, style: TextStyle(fontSize: 26)),
                        ),
                      );
                    }).toList(),
                  ),
                  TextField(
                    decoration: InputDecoration(labelText: "Add a note"),
                    controller: TextEditingController(text: note),
                    onChanged: (val) => note = val,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedEmoji != null) {
                      setState(() {
                        _moods[dateKey(date)] = Mood(
                          emoji: selectedEmoji!,
                          note: note ?? '',
                        );
                      });
                      saveMoods();
                      Navigator.pop(ctx);
                    }
                  },
                  child: Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    return Scaffold(
      appBar: AppBar(
        title: Text("Mood Tracker"),
        backgroundColor: Color(0xFFD8BFD8),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                "Mon",
                "Tue",
                "Wed",
                "Thu",
                "Fri",
                "Sat",
                "Sun",
              ].map((d) => Expanded(child: Center(child: Text(d)))).toList(),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: daysInMonth,
              itemBuilder: (context, index) {
                final date = DateTime(now.year, now.month, index + 1);
                final mood = _moods[dateKey(date)];

                return GestureDetector(
                  onTap: () => _openMoodDialog(context, date),
                  child: Container(
                    margin: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: mood != null ? Colors.pink[50] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Text(
                            "${date.day}",
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        Center(
                          child: Text(
                            mood?.emoji ?? "",
                            style: TextStyle(fontSize: 22),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
