# CHARIVA

Traditional Story Characters — a culture and heritage learning app for Indian epics, mythology and folklore, built with Flutter and a C++17 SQLite REST backend. Guest access works fully offline using bundled data.

## Project structure

- `CHARIVA/frontend/` — Flutter app (`chariva`, Dart 3.14, `material_ui`, `flutter_svg`, `http`, `shared_preferences`)
- `CHARIVA/backend/` — C++17 Winsock2 REST API (`chariva_server.cpp`, `CMakeLists.txt`, `build_backend.bat`)
- `CHARIVA/database/` — `schema.sql`, `seed.sql`, `chariva.db` (12 characters, 12 tales, 12 quiz questions)
- `CHARIVA/images/` — welcome and character SVG illustrations
- `CHARIVA/assets/` — captured UI screenshots
- `apk/` — release APKs copied here after a build (currently no APK)
- `CHANGELOG.md` — commit-by-commit progression log
- `IMPLEMENTATION_PLAN.md` — original milestone plan

## Setup

Prerequisites: Flutter 3.50.3 (Dart 3.14), Git, and for the backend on Windows MinGW-w64 `g++` at `C:\msys64\ucrt64\bin\g++.exe` with `libsqlite3.a` at `C:\msys64\ucrt64\lib\libsqlite3.a`. Android SDK is required for APK builds.

```powershell
cd CHARIVA\frontend
flutter pub get
flutter analyze
flutter test
```

## Localhost commands

Frontend preview (Chrome, port 8080):

```powershell
cd CHARIVA\frontend
flutter run -d chrome --web-port=8080
```

Backend (port 8081, local SQLite):

```powershell
cd CHARIVA\backend
.\build_backend.bat
.\..\build\chariva_server.exe 8081 .\..\database\chariva.db
```

Health check: `Invoke-WebRequest http://127.0.0.1:8081/api/health`

Optional API wiring in the app (offline-first by default): pass `--dart-define=CHARIVA_API_URL=https://your-frontend-url` to `flutter run`, or set the API URL in the Profile screen and disable Offline-only mode.

## Verified status

- `flutter analyze`: no issues.
- `flutter test`: 8/8 tests pass.
- Backend compiled to `CHARIVA/build/chariva_server.exe`; `/api/health` and `/api/characters?culture=Ramayana` verified locally on port 8081.
- Chrome preview verified HTTP 200 at `http://localhost:8080`.

## APK download link, QR code and production backend URL

Not published: no Android SDK (`flutter doctor` reports Android toolchain unavailable), no `adb`, no built `.apk`, and no hosting account, domain or credentials were provided. Therefore no public HTTPS APK download link, no APK QR code PNG, and no production backend URL are claimed here. No Expo application was developed, so no Expo Go QR applies.

To complete these once credentials and the Android SDK are available:

1. Install Android SDK and run `cd CHARIVA\frontend; flutter build apk --release`, then copy `build\app\outputs\flutter-apk\app-release.apk` to `apk\chariva-1.0.0.apk`.
2. Configure a production keystore before publishing (release builds currently use the Flutter debug signing config).
3. Upload the APK to a public HTTPS host, then generate a QR code PNG pointing to that verified APK URL.
4. Deploy `CHARIVA/backend/chariva_server.exe --public` behind HTTPS and set `CHARIVA_API_URL` to the verified production URL.
