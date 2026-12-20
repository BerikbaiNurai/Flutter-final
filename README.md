# WASTELESS

A Flutter learning project for household reuse, recycling guidance and waste action tracking.

## Current implementation
- Material 3 light and dark themes, five-tab navigation.
- Dashboard with session-backed Eco Points and item counts.
- Manual category selection and Reuse / Recycle / Dispose actions. No AI image recognition or camera/gallery plugin is connected.
- Reuse idea catalog with materials, steps and completion rewards.
- Impact and session history. State is in memory and resets when the app restarts.
- Local demo profile. Firebase, login, map data, notifications and challenges are not connected.

## Requirements
Flutter SDK and Dart SDK. The Flutter command did not return during initial project setup in this environment; SDK versions and a successful run have not been verified.

## Run
```sh
flutter pub get
flutter run
```

## Architecture
This first demo keeps state in the root widget and uses separate page/widget classes in `lib/main.dart`. Before extending the project, split into feature folders and add repositories and Riverpod state providers. No fake local collection points or environmental impact estimates are shown.

## Data schema proposal
`WasteAction(id, category, action, createdAt, points)`; `ReuseIdea(id, title, description, materials, steps, difficulty, minutes)`; `Challenge(id, title, cadence, reward, completedAt)`; `UserProfile(id, displayName, email, ecoPoints, themeMode)`. Persistent storage and Firebase mapping remain future work.

## Limitations
This is an initial interactive prototype, not the full capstone scope. Authentication, persistence, camera/gallery, AI, location/map, recycling rules by locality, challenge anti-duplication, charts, tests, release signing and screenshots remain unimplemented. Do not present this state as a tested production app.
