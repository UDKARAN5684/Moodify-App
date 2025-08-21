import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'mood_detection_screen.dart';
import 'mood_history_screen.dart';
import 'profile_screen.dart';
import 'playlists_page.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? detectedMood;

  void getMood() async {
    User? user = FirebaseAuth.instance.currentUser;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(Duration(days: 1));

    try {
      if (user != null) {
        // Store data in Firestore
        final querySnapshot = await FirebaseFirestore.instance
        .collection('mood_results')
        .where('userId', isEqualTo: user.uid)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay))
        .get();

        // Convert the documents to a list of maps and get the first map
        Map<String, dynamic> data = querySnapshot.docs.map((doc) => doc.data()).toList()[0];

        setState(() {
          detectedMood = data["averageMood"];
        });
        
      } else {
        throw Exception("User not logged in!");
      }
    } catch(e) {
      debugPrint(e.toString());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Cannot get today's mood!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moodify'),
        backgroundColor: const Color.fromARGB(255, 59, 138, 255),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildFeatureTile(
              context,
              title: 'Detect Mood',
              icon: Icons.mood,
              color: Colors.blueAccent,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MoodDetectionScreen(),
                  ),
                );
              },
            ),
            _buildFeatureTile(
              context,
              title: 'Mood History',
              icon: Icons.history,
              color: Colors.blue.shade300,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MoodHistoryScreen(),
                  ),
                );
              },
            ),
            _buildFeatureTile(
              context,
              title: 'Playlists',
              icon: Icons.playlist_play,
              color: Colors.blue.shade400,
              onTap: () {
                if (detectedMood == null) {
                  ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text("Cannot get today's mood!")));
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PlaylistsPage(mood: detectedMood!),
                  ),
                );
              },
            ),
            _buildFeatureTile(
              context,
              title: 'Profile',
              icon: Icons.person,
              color: Colors.blue.shade500,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
