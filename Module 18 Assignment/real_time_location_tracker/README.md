# real_time_location_tracker

Real-time location tracking app using Google Maps and Geolocator.

## Screenshot

<img src="screenshots/location_tracker.png" alt="Real-Time Location Tracker" width="250">

## Google Maps setup

The Google Maps API key is intentionally excluded from source control.

For Android, add the following to `android/local.properties`:

```properties
GOOGLE_MAPS_API_KEY=your_api_key
```

For iOS, create `ios/Flutter/GoogleMaps.xcconfig`:

```xcconfig
GOOGLE_MAPS_API_KEY = your_api_key
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
