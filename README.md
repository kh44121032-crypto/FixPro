# FixPro

A home services booking app built with Flutter + Firebase.

## Getting Started

When you first open the project run below command to install dependencies.

```bash
flutter pub get
```

## Build APK

```bash
flutter build apk
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

Copy the APK to your Android device and install it.

## Report Location
**docs** folder

## Project Structure

```
build/
└── app/outputs/flutter-apk/
    └── app-release.apk   → Release APK

lib/
├── constants/     → Fixed values (service categories)
├── controllers/   → App logic (GetX controllers)
├── models/        → Data classes (User, Worker, Booking)
├── screens/       → App pages
│   ├── auth/      → Login & signup
│   ├── customer/  → Customer screens
│   └── worker/    → Worker screens
├── theme/         → Colors & styles
├── utils/         → Helper functions
├── widgets/       → Reusable UI components
└── main.dart      → App entry point
```
