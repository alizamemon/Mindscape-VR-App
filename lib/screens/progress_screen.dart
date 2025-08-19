// Updated: progress_screen.dart
// import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class ProgressScreen extends StatefulWidget {
  final Map<String, int> dblevels;
  const ProgressScreen({super.key, required this.dblevels});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  double _progress = 0.0;
  late List<String> themes;
  late Map<String, int> levels;
  final List<String> achievements = [];

  @override
  void initState() {
    super.initState();
    themes = widget.dblevels.keys.toList();
    levels = widget.dblevels;
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    int passedCount = 0;
    const int totalLevelsPerTheme = 3; // There are 3 levels per theme.

    for (var theme in themes) {
      int themeLevel = levels[theme] ?? 0;
      // Iterate up to the highest completed level for the theme
      for (int i = 1; i <= themeLevel; i++) {
        String levelKey = 'Level$i';
        passedCount++;
        achievements.add('$theme - $levelKey');
      }
    }

    // Calculate the total number of levels by multiplying the number of themes
    // by the number of levels per theme.
    final int totalLevels = themes.length * totalLevelsPerTheme;

    setState(() {
      print('Total Passed Levels: $passedCount');
      print('Total Levels: $totalLevels');
      // Ensure totalLevels is not zero to prevent division by zero
      _progress = totalLevels > 0 ? passedCount / totalLevels : 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Tracker"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Circular Progress Indicator
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: _progress,
                      strokeWidth: 10,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation(Colors.green),
                    ),
                  ),
                  Text(
                    "${(_progress * 100).round()}%",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            /// Achievements Section
            const Text(
              "Achievements",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            achievements.isEmpty
                ? const Text("No achievements yet.")
                : Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    children: achievements
                        .map((e) => Chip(
                              label: Text(e),
                              backgroundColor: Colors.green.shade200,
                            ))
                        .toList(),
                  ),
            const SizedBox(height: 30),

            /// Completed Themes
            const Text(
              "Completed Themes",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  _buildCompletedLesson("Jungle Quest", Colors.green.shade700),
                  _buildCompletedLesson("Solar Space", Colors.blue),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget for Completed Lessons
  Widget _buildCompletedLesson(String title, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      color: color.withOpacity(0.8),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        trailing: const Icon(Icons.check_circle, color: Colors.white),
      ),
    );
  }
}
