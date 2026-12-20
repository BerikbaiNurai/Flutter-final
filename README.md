# WASTELESS

**Don't throw it away.** A Flutter prototype that helps people choose a second life for everyday items.

## Current prototype

- A refreshed green dashboard with quick paths into scanning and reuse ideas.
- Scan flow with camera and gallery photo selection, browser-side MobileNet image classification, editable material suggestions, and one clear Reuse / Recycle / Dispose choice. The selected action opens material-specific instructions before it can be marked done.
- Explore ideas separated into ready-to-try and completed sections.
- Impact screen with a live reuse/recycling donut chart and Eco Points progress.
- Profile for Norai with editable name, contact email, bio, profile photo, and theme choice.

## Run

```sh
flutter pub get
flutter run -d chrome
```

## Prototype limits

Profile, action history, and completed ideas are held in app memory and reset when the app restarts. Authentication and cloud sync are not connected. Browser classification downloads TensorFlow.js and MobileNet from a CDN on the first scan; generic object labels may be uncertain, so the suggested material can be corrected before acting. Camera and gallery access depend on platform support and permissions.
