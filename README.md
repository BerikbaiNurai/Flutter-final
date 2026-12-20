# WASTELESS

**Don't throw it away.** A Flutter prototype that helps people choose a second life for everyday items.

## Current prototype

- A refreshed green dashboard with quick paths into scanning and reuse ideas.
- Scan flow with camera and gallery photo selection, material categories, and Reuse / Recycle / Dispose suggestions. Suggestions use the category selected by the user; image recognition is not connected.
- Explore ideas separated into ready-to-try and completed sections.
- Impact screen with a live reuse/recycling donut chart and Eco Points progress.
- Profile for Norai with editable name, contact email, bio, profile photo, and theme choice.

## Run

```sh
flutter pub get
flutter run -d chrome
```

## Prototype limits

Profile, action history, and completed ideas are held in app memory and reset when the app restarts. Authentication, cloud sync, and AI image recognition are not connected. Camera and gallery access depend on platform support and permissions.
