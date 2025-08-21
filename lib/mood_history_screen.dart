import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MoodHistoryScreen extends StatefulWidget {
  const MoodHistoryScreen({Key? key}) : super(key: key);

  @override
  State<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends State<MoodHistoryScreen> {
  late Map<DateTime, String> moodData; // To store moods for each date
  late Map<DateTime, Color> moodColors; // To store colors for each date's mood
  late DateTime selectedDate;
  final TextEditingController _journalController = TextEditingController();

  // Define mood-color mapping
  final Map<String, Color> moodColorMapping = {
    'Neutral': Colors.yellow,
    'Calm': Colors.blue,
    'Happy': Colors.lightGreen,
    'Very Happy': Colors.green,
    'Excited': Colors.blue.shade900,
    'Sad': const Color.fromARGB(255, 216, 66, 56),
    'Angry': const Color.fromARGB(255, 175, 8, 8),
  };

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    moodData = {};
    moodColors = {};
    loadMoodData();
  }

  void saveMoodToFirebase(DateTime date, String mood) async {
    try {
      await FirebaseFirestore.instance
          .collection('mood_history')
          .doc(date.toIso8601String())
          .set({'mood': mood});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save mood: $e')),
      );
    }
  }

  void loadMoodData() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('mood_history').get();
      final data = {
        for (var doc in snapshot.docs) DateTime.parse(doc.id): doc['mood'] as String
      };
      final colorData = {
        for (var date in data.keys)
          date: moodColorMapping[data[date]] ?? Colors.transparent
      };
      setState(() {
        moodData = data;
        moodColors = colorData;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load mood data: $e')),
      );
    }
  }

  void selectMood(String mood) {
    setState(() {
      moodData[selectedDate] = mood;
      moodColors[selectedDate] = moodColorMapping[mood] ?? Colors.transparent;
    });
    saveMoodToFirebase(selectedDate, mood);
    Navigator.pop(context); // Close the sub-screen
  }

  void showMoodPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Your Mood',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              // Emoji Row without descriptions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _moodEmoji('😐', 'Neutral'),
                  _moodEmoji('😌', 'Calm'),
                  _moodEmoji('🙂', 'Happy'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _moodEmoji('😊', 'Very Happy'),
                  _moodEmoji('😃', 'Excited'),
                  _moodEmoji('😢', 'Sad'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _moodEmoji('😡', 'Angry'),
                ],
              ),
              const SizedBox(height: 20),
              // Journal Entry Section
              TextField(
                controller: _journalController,
                decoration: const InputDecoration(
                  labelText: 'Journal Entry (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 10),
              // Show submit button if journal has text
              _journalController.text.isNotEmpty
                  ? ElevatedButton(
                      onPressed: () {
                        // Submit the journal entry if needed
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Journal Entry Submitted')),
                        );
                        Navigator.pop(context); // Close the bottom sheet
                      },
                      child: const Text('Submit'),
                    )
                  : Container(), // Empty container if no text
            ],
          ),
        );
      },
    );
  }

  Widget _moodEmoji(String emoji, String mood) {
    return GestureDetector(
      onTap: () => selectMood(mood),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 40)), // Smaller emoji size
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood History'),
        backgroundColor: Colors.blue.shade900,
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2000, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: selectedDate,
            selectedDayPredicate: (day) => isSameDay(selectedDate, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                selectedDate = selectedDay;
              });
              showMoodPicker();
            },
            calendarFormat: CalendarFormat.month,
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              leftChevronIcon: Icon(Icons.arrow_left, color: Colors.blue.shade900),
              rightChevronIcon: Icon(Icons.arrow_right, color: Colors.blue.shade900),
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                final mood = moodData[day];
                final moodColor = moodColors[day];
                if (mood != null && moodColor != null) {
                  return Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [moodColor.withOpacity(0.7), moodColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  );
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: moodData.keys.length,
              itemBuilder: (context, index) {
                final date = moodData.keys.elementAt(index);
                final mood = moodData[date];
                return ListTile(
                  title: Text(
                    '${date.year}-${date.month}-${date.day}',
                    style: TextStyle(color: Colors.blue.shade900),
                  ),
                  subtitle: Text(mood ?? '', style: const TextStyle(fontSize: 16)),
                  trailing: mood != null
                      ? Icon(Icons.circle, color: moodColors[date], size: 24)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
