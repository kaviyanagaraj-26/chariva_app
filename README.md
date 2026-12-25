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

## Screenshots

Genuine captures of the running CHARIVA application (Chrome live preview), saved in `assets/screenshots/`.

| Home | Characters |
| :---: | :---: |
| [![Home](assets/screenshots/01-home.png)](assets/screenshots/01-home.png) | [![Characters](assets/screenshots/02-characters.png)](assets/screenshots/02-characters.png) |

| Character Detail | Stories |
| :---: | :---: |
| [![Character Detail](assets/screenshots/07-character-detail.png)](assets/screenshots/07-character-detail.png) | [![Stories](assets/screenshots/03-stories.png)](assets/screenshots/03-stories.png) |

| Story Reader | Cultural Quiz |
| :---: | :---: |
| [![Story Reader](assets/screenshots/08-story-reader.png)](assets/screenshots/08-story-reader.png) | [![Quiz](assets/screenshots/04-quiz.png)](assets/screenshots/04-quiz.png) |

| Saved Collection | Profile & Settings |
| :---: | :---: |
| [![Saved](assets/screenshots/05-saved.png)](assets/screenshots/05-saved.png) | [![Profile](assets/screenshots/06-profile.png)](assets/screenshots/06-profile.png) |

## APK download link, QR code and production backend URL

`flutter build apk --release` succeeded and produced `apk/chariva-1.0.0.apk` (53,564,824 bytes). A LAN-only direct link and QR code PNG (`CHARIVA/images/apk_download_qr.png`) were verified on the local Wi-Fi, but no public HTTPS host, domain or credentials were provided, so no public HTTPS APK link or production backend URL is claimed. No Expo application was developed, so no Expo Go QR applies.

To publish publicly:

1. Configure a production keystore before publishing (release builds currently use the Flutter debug signing config).
2. Upload `apk/chariva-1.0.0.apk` to a public HTTPS host and regenerate the QR code PNG with that URL.
3. Deploy `CHARIVA/backend/chariva_server.exe --public` behind HTTPS and set `CHARIVA_API_URL` to the verified production URL.
