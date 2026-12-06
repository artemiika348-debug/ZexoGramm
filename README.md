# ZexoGramm Android starter

This is an initial Flutter UI project for the ZexoGramm phone sign-in flow.

## Important
The current screen is a UI prototype only. It does **not** send SMS, create accounts, or verify codes. Never treat the entered demo code as authentication. A real release needs a backend, an SMS provider, rate limiting, abuse protection, privacy terms, and secure configuration.

## Build
1. Install Flutter and Android Studio.
2. From this folder run:
   - `flutter pub get`
   - `flutter run`
3. To create a test APK:
   - `flutter build apk --debug`
   - Output: `build/app/outputs/flutter-apk/app-debug.apk`

For a distributable release APK, configure a private signing key and follow the official Flutter Android release guide: https://docs.flutter.dev/deployment/android

Do not commit signing keys, passwords, API secrets, or service credentials.
