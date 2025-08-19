import 'package:flutter/material.dart';
import 'quiz_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ThemePage extends StatefulWidget {
  final String themeName;

  const ThemePage({super.key, required this.themeName});

  @override
  State<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<ThemePage> {
  FirebaseFirestore db = FirebaseFirestore.instance;
  int userAge = 5;

  // Track completion per theme
  late Map<String, bool> defaultLevelCompletion, levelCompletion;

  late List<Map<String, dynamic>> levels;

  @override
  void initState() {
    super.initState();
    defaultLevelCompletion = {
      'Level1': true,
      'Level2': false,
      'Level3': false,
    };
    String? userId = getCurrentUserId();

    if (userId == null) {
      return;
    }
    levelCompletion = defaultLevelCompletion;
    getLevelCompletion(userId).then((value) {
      levelCompletion = value;
      setState(() {});
    });
    levels = _getLevelsForAge(widget.themeName, userAge);
  }

  Future<Map<String, bool>> getLevelCompletion(String userId) async {
    final docRef =
        FirebaseFirestore.instance.collection(userId).doc(widget.themeName);

    try {
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data();
        return {
          'Level1': data?['level1'] ?? defaultLevelCompletion['Level1']!,
          'Level2': data?['level2'] ?? defaultLevelCompletion['Level2']!,
          'Level3': data?['level3'] ?? defaultLevelCompletion['Level3']!,
        };
      } else {
        // Document doesn't exist, use defaults
        return defaultLevelCompletion;
      }
    } catch (e) {
      print("Error getting level completion: $e");
      return defaultLevelCompletion; // On error, use defaults
    }
  }

  Future<void> updateLevelCompletionToFirestore(
      Map<String, bool> levelCompletion) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("No user is logged in.");
        return;
      }

      final docRef =
          FirebaseFirestore.instance.collection(user.uid).doc(widget.themeName);

      await docRef.set({
        'level1': levelCompletion['Level1'],
        'level2': levelCompletion['Level2'],
        'level3': levelCompletion['Level3'],
      }, SetOptions(merge: true)); // merge keeps existing fields

      print("Level completion updated successfully.");
    } catch (e) {
      print("Failed to update level completion: $e");
    }
  }

  String? getCurrentUserId() {
    User? user = FirebaseAuth.instance.currentUser;
    return user?.uid;
  }

  @override
  Widget build(BuildContext context) {
    String bannerImage = _getBannerImage(widget.themeName);
    String bannerTitle = _getBannerTitle(widget.themeName);

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.themeName), backgroundColor: Colors.green[800]),
      body: Column(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(bannerImage), fit: BoxFit.cover),
            ),
            child: Center(
              child: Text(
                bannerTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                        blurRadius: 5,
                        color: Colors.black,
                        offset: Offset(2, 2))
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: levels.length,
              itemBuilder: (context, index) {
                return _buildLevelCard(context, levels[index]['title'], index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, String title, int index) {
    bool isUnlocked = switch (index) {
      0 => true,
      1 => levelCompletion['Level2'] ?? false,
      2 => levelCompletion['Level3'] ?? false,
      _ => false,
    };

    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: isUnlocked ? Colors.green[600] : Colors.grey[400],
      child: ListTile(
        leading: Icon(
          isUnlocked ? Icons.lock_open : Icons.lock,
          color: Colors.white,
        ),
        title: Text(
          title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        trailing: Icon(
          isUnlocked ? Icons.play_arrow : Icons.lock,
          color: Colors.white,
        ),
        onTap: () async {
          if (index == 0) {
            _showLevelStartMessage(context, title);
          } else if (!isUnlocked) {
            bool result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    QuizPage(theme: widget.themeName, levelIndex: index + 1),
              ),
            );

            if (result == true) {
              setState(() {
                if (index == 1) levelCompletion['Level2'] = true;
                if (index == 2) levelCompletion['Level3'] = true;
                updateLevelCompletionToFirestore(levelCompletion);
              });

              _showLevelStartMessage(context, title);
            }
          } else {
            _showLevelStartMessage(context, title);
          }
        },
      ),
    );
  }

  void _showLevelStartMessage(BuildContext context, String levelTitle) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Starting $levelTitle...',
          style: const TextStyle(fontSize: 13),
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
        backgroundColor: Colors.black87,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      ),
    );
  }

  List<Map<String, dynamic>> _getLevelsForAge(String theme, int age) {
    if (age >= 4 && age <= 12) {
      if (theme == "Jungle Quest") {
        return [
          {"title": "LEVEL 1: Alphabet Safari"},
          {"title": "LEVEL 2: Jungle Number Quest"},
          {"title": "LEVEL 3: Animal Habitat Explorer"},
        ];
      } else if (theme == "Solar Space") {
        return [
          {"title": "LEVEL 1: Astro Discovery"},
          {"title": "LEVEL 2: Cosmic Classification"},
          {"title": "LEVEL 3: Grand Tour"},
        ];
      }
    }
    return [];
  }

  String _getBannerImage(String theme) {
    return switch (theme) {
      "Jungle Quest" => 'assets/jungle.jpeg',
      "Solar Space" => 'assets/space.jpeg',
      _ => 'assets/default.jpeg',
    };
  }

  String _getBannerTitle(String theme) {
    return switch (theme) {
      "Jungle Quest" => "Jungle Quest - Levels",
      "Solar Space" => "Solar Space - Levels",
      _ => "Levels",
    };
  }
}
