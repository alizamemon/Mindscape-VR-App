import 'package:flutter/material.dart';
import 'theme_page.dart';
import 'progress_screen.dart';
import 'login_screen.dart'; // Ensure this is imported
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _progressValue = 0.0;
  Map<String, int> levels = {};
  String? email;

  @override
  void initState() {
    super.initState();
    _fetchProgressValue();
  }

  void _fetchProgressValue() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => LoginScreen()));
      return;
    }
    // email
    email = user.email ?? "No email";

    // fetch data from Firestore
    await FirebaseFirestore.instance
        .collection(user.uid)
        .snapshots()
        .listen((event) {
      FirebaseFirestore.instance.collection(user.uid).get().then((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          Map<String, int> levels = {};
          for (var doc in snapshot.docs) {
            levels[doc.id] = 0;
            if (doc.data()['level1'] ?? false) levels[doc.id] = 1;
            if (doc.data()['level2'] ?? false) levels[doc.id] = 2;
            if (doc.data()['level3'] ?? false) levels[doc.id] = 3;
          }
          int MAX_LEVEL = 6;
          int currentLevel = levels.values.fold(0, (a, b) => a + b);
          setState(() {
            _progressValue = currentLevel / MAX_LEVEL;
            this.levels = levels;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    Color primaryColor =
        Colors.green.shade800; // Unified color for button & progress bar

    return Scaffold(
      body: Column(
        children: [
          /// Gradient AppBar with Profile & Logout
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Profile Picture with Animation
                GestureDetector(
                  onTap: () => _showProfileDialog(context, levels, email!),
                  child: Hero(
                    tag: 'profilePic',
                    child: CircleAvatar(
                      radius: 25,
                      backgroundImage: AssetImage('assets/kk.png'),
                      backgroundColor: Colors.grey.shade200,
                    ),
                  ),
                ),

                /// App Title
                Text(
                  "Mindscape VR",
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),

                /// Logout Button with Confirmation
                IconButton(
                  icon: Icon(Icons.logout, color: Colors.black),
                  onPressed: () => _showLogoutDialog(context),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          /// Welcome Text with Progress Bar
          Text(
            "Welcome to Mindscape VR!",
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          SizedBox(height: 5),
          Text("Explore. Learn. Experience.",
              style: TextStyle(fontSize: 18, color: Colors.black54)),
          SizedBox(height: 10),

          /// Progress Bar (Now Matches Button Color)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: LinearProgressIndicator(
              value: _progressValue,
              backgroundColor: Colors.grey[300],
              color: Colors.deepPurple.shade600, // Matching color
            ),
          ),

          SizedBox(height: 30),

          /// Choose Theme Section
          Text(
            "Choose Your Theme",
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          SizedBox(height: 20),

          /// Grid-Based Theme Selection
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildThemeButton(context, "Jungle Quest", "assets/jungle.jpeg",
                    Colors.green[900]!),
                _buildThemeButton(
                    context, "Solar Space", "assets/space.jpeg", Colors.blue),
              ],
            ),
          ),

          /// Progress Tracking Button (Same as Progress Bar)
          AnimatedContainer(
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            margin: EdgeInsets.symmetric(vertical: 10),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.deepPurple.shade600, // Same as progress bar
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            ProgressScreen(dblevels: this.levels)));
              },
              child: Text("View Progress",
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),

          /// Compact Footer (Remains Unchanged)
          Container(
            padding: EdgeInsets.symmetric(vertical: 8),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.green.shade900, // Footer color remains different
            ),
            child: Center(
              child: Text(
                "© 2025 Mindscape VR",
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Logout Confirmation Dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirm Logout"),
        content: Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                (route) => false, // Removes all previous routes from the stack
              );
            },
            child: Text("Logout"),
          ),
        ],
      ),
    );
  }

  /// Profile Popup Dialog with Progress Tracking
  Future<void> _showProfileDialog(
      BuildContext context, Map<String, int> levels, String email) async {
    int MAX_LEVEL = 6;
    int currentLevel = levels.values.fold(0, (a, b) => a + b);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: AssetImage('assets/kk.png'),
                  backgroundColor: Colors.grey.shade200,
                ),
                SizedBox(height: 15),
                Text(email,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black)),
                // Text("Age: 5",
                //     style: TextStyle(fontSize: 18, color: Colors.black)),
                // Text("Level: 1",
                //     style: TextStyle(fontSize: 18, color: Colors.black)),
                for (var theme in levels.keys)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      "$theme: Level ${levels[theme]}",
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
                  ),
                SizedBox(height: 10),
                LinearProgressIndicator(
                    value: currentLevel / MAX_LEVEL,
                    backgroundColor: Colors.grey[300]),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.green),
                  child: Text("Close"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Reusable Theme Button
  Widget _buildThemeButton(
      BuildContext context, String title, String imagePath, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ThemePage(themeName: title)));
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(colors: [color.withOpacity(0.7), color]),
          image: DecorationImage(
              image: AssetImage(imagePath),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.2), BlendMode.darken)),
        ),
        child: Center(
          child: Text(title,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
        ),
      ),
    );
  }
}
