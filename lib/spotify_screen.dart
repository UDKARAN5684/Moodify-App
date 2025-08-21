import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Ensure this dependency is added in pubspec.yaml

class SpotifyScreen extends StatelessWidget {
  final String spotifyUrl;

  const SpotifyScreen({Key? key, required this.spotifyUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Spotify Playlist"),
        backgroundColor: const Color.fromARGB(255, 59, 138, 255),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Enjoy the Playlist!",
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: () async {
                final Uri url = Uri.parse(spotifyUrl);
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Could not launch $spotifyUrl"),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade400,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30.0, vertical: 12.0),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text("Open in Spotify"),
            ),
          ],
        ),
      ),
    );
  }
}
