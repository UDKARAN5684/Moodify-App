# Moodify

A Flutter app that checks in on your mood and suggests Spotify playlists to match.

## Features

- **Mood check-in:** six short questions, answered on a slider, give a result of Happy, Calm or Sad
- **Matching playlists:** each result opens a set of Spotify playlists
- **Mood history:** pick a mood for any day on a calendar
- **Accounts:** sign up and log in with email and password

## Built with

| Part | Tool |
|---|---|
| App | Flutter, Dart |
| Accounts | Firebase Authentication |
| Data | Cloud Firestore |
| Calendar | `table_calendar` |
| Opening playlists | `url_launcher` |

## Run it locally

You need the Flutter SDK with Dart 3.5.3 or later, and a Firebase project.

```bash
git clone https://github.com/UDKARAN5684/Moodify-App.git
cd Moodify-App
flutter pub get
```

To use your own Firebase project, turn on email and password sign-in, create a Firestore database, then run:

```bash
flutterfire configure
flutter run
```

## Project structure

```text
lib/
  main.dart                    Starts Firebase and the app
  splash_screen.dart           Opening screen
  login_screen.dart            Log in
  register_screen.dart         Sign up
  home_screen.dart             Home
  mood_detection_screen.dart   Mood check-in
  playlists_page.dart          Playlists for each mood
  mood_history_screen.dart     Mood calendar
  profile_screen.dart          Profile
```
