import 'package:flutter/material.dart';
import 'package:moodify/home_screen.dart';
import 'package:moodify/playlists_page.dart';

class MoodDetectionScreen extends StatefulWidget {
  const MoodDetectionScreen({Key? key}) : super(key: key);

  @override
  _MoodDetectionScreenState createState() => _MoodDetectionScreenState();
}

class _MoodDetectionScreenState extends State<MoodDetectionScreen> {
  final List<String> questions = [
    'How would you describe your overall mood today?',
    'How are you feeling emotionally right now?',
    'How would you rate your overall mood?',
    'How is your work/study life going?',
    'How is your personal life going?',
    'How is your energy level today?',
  ];

  int currentIndex = 0;
  List<double?> answers = List.filled(6, null);

  void onAnswer(double value) {
    setState(() {
      answers[currentIndex] = value;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (currentIndex < questions.length - 1) {
        setState(() {
          currentIndex++;
        });
      }
    });
  }

  void previousQuestion() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
      });
    }
  }

  void _showResult() {
    List<double> validAnswers = answers.map((e) => e ?? 0.0).toList();
    double averageMood =
        validAnswers.reduce((a, b) => a + b) / validAnswers.length;

    String mood = "";
    Color moodColor = Colors.grey;
    IconData moodIcon = Icons.sentiment_neutral;

    if (averageMood <= -1) {
      mood = 'Sad';
      moodColor = const Color.fromARGB(255, 206, 42, 42);
      moodIcon = Icons.sentiment_dissatisfied;
    } else if (averageMood >= 1) {
      mood = 'Happy';
      moodColor = const Color.fromARGB(255, 83, 194, 9);
      moodIcon = Icons.sentiment_very_satisfied;
    } else {
      mood = 'Calm';
      moodColor = const Color.fromARGB(255, 39, 101, 236);
      moodIcon = Icons.sentiment_satisfied;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                moodIcon,
                color: moodColor,
                size: 80,
              ),
              const SizedBox(height: 16),
              Text(
                'Your Mood Today',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                mood,
                style: TextStyle(
                  fontSize: 20,
                  color: moodColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlaylistsPage(mood: mood),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: moodColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text(
                  'Play Mood-Based Music',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HomeScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Back to Home',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _animatedButton({required String text, required VoidCallback onPressed}) {
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 200),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Detection'),
        backgroundColor: const Color.fromARGB(255, 59, 138, 255),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              questions[currentIndex],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
            const SizedBox(height: 40),

            Slider(
              value: answers[currentIndex] ?? 0.0,
              min: -2.0,
              max: 2.0,
              divisions: 4,
              onChanged: onAnswer,
              activeColor: Colors.blue.shade700,
              inactiveColor: Colors.grey.shade300,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Column(
                  children: [
                    Text('😢', style: TextStyle(fontSize: 30)),
                    Text('Very Sad', style: TextStyle(fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    Text('😟', style: TextStyle(fontSize: 30)),
                    Text('Worried', style: TextStyle(fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    Text('😐', style: TextStyle(fontSize: 30)),
                    Text('Neutral', style: TextStyle(fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    Text('🙂', style: TextStyle(fontSize: 30)),
                    Text('Happy', style: TextStyle(fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    Text('😃', style: TextStyle(fontSize: 30)),
                    Text('Very Happy', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),

            if (currentIndex == questions.length - 1) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _animatedButton(
                    text: 'Previous',
                    onPressed: previousQuestion,
                  ),
                  _animatedButton(
                    text: 'Submit',
                    onPressed: _showResult,
                  ),
                ],
              ),
            ] else if (currentIndex > 0) ...[
              _animatedButton(
                text: 'Previous',
                onPressed: previousQuestion,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
