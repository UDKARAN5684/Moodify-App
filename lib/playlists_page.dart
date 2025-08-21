import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:animate_do/animate_do.dart';

class PlaylistsPage extends StatelessWidget {
  final String mood; // The detected mood
  PlaylistsPage({Key? key, required this.mood}) : super(key: key);

  final List<String> quotes = [
    "🌟 Every moment is a fresh beginning. - T.S. Eliot",
    "🌈 You're stronger than you think.",
    "💫 Happiness is not far—it's within you.",
    "🌿 Breathe. This too shall pass.",
    "🌻 Gratitude turns what we have into enough.",
    "🌞 Even the darkest night will end, and the sun will rise. - Victor Hugo",
    "🕊️ Let go of what you can't control.",
    "🌸 Small steps lead to big changes.",
  ];

  final Map<String, List<String>> playlists = {
    "Happy": [
      "https://open.spotify.com/playlist/37i9dQZF1DWTwbZHrJRIgD?si=XMWFBU2NQwyJ64nn4U5E9g&nd=1&dlsi=236439a99b684d23",
      "https://open.spotify.com/playlist/37i9dQZF1EIgG2NEOhqsD7",
      "https://open.spotify.com/playlist/37i9dQZF1DXdPec7aLTmlC",
      "https://open.spotify.com/playlist/37i9dQZF1DX4fpCWaHOned",
      "https://open.spotify.com/playlist/37i9dQZF1DX2sUQwD7tbmL",
      "https://open.spotify.com/playlist/37i9dQZF1DX9XIFQuFvzM4",
    ],
    "Sad": [
      "https://open.spotify.com/playlist/37i9dQZF1DXdFesNN9TzXT",
      "https://open.spotify.com/playlist/37i9dQZF1DXarebqD2nAVg",
      "https://open.spotify.com/playlist/37i9dQZF1DWX7nMmBhSzhN",
      "https://open.spotify.com/playlist/37i9dQZF1DX33haVNk7fCy",
      "https://open.spotify.com/playlist/37i9dQZF1DXdipfKDeMPTE",
      "https://open.spotify.com/playlist/37i9dQZF1DX7vu1ck1olx9",
    ],
    "Calm": [
      "https://open.spotify.com/playlist/1IvEH3HDObcFnkFW6zeWvM",
      "https://open.spotify.com/playlist/0cj48sijCRDJ3Hatx1k1vJ",
      "https://open.spotify.com/playlist/37i9dQZF1DWZeKCadgRdKQ",
      "https://open.spotify.com/playlist/37i9dQZF1DWXe9gFZP0gtP",
      "https://open.spotify.com/playlist/1Dk9SeguLL5qTnjfyX5VnZ",
      "https://open.spotify.com/playlist/37i9dQZF1DWXLeA8Omikj7",
    ],
  };

  // Function to launch Spotify URL
  Future<void> _openSpotify(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url)); // Opens Spotify playlist in the Spotify app or browser
    } else {
      throw 'Could not open Spotify playlist.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text("Moodify Playlists"),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          // Carousel Slider for Quotes
          CarouselSlider(
            items: quotes.map((quote) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 10.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade100, Colors.blue.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade400,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      quote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
            options: CarouselOptions(
              height: 150,
              autoPlay: true,
              enlargeCenterPage: true,
              aspectRatio: 16 / 9,
            ),
          ),
          const SizedBox(height: 20),
          // Playlists Section
          Expanded(
            child: ListView.builder(
              itemCount: playlists[mood]?.length ?? 0,
              itemBuilder: (context, index) {
                final playlistUrl = playlists[mood]![index];
                return FadeInUp(
                  delay: Duration(milliseconds: index * 200),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Icon(Icons.music_note, color: Colors.blue.shade600),
                    ),
                    title: Text(
                      "Playlist ${index + 1}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, color: Colors.blue.shade400),
                    onTap: () {
                      _openSpotify(playlistUrl); // Open the playlist URL
                    },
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
