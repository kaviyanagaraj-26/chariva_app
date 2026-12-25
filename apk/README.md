# apk/

Release APKs are copied here after a build. Generated artifacts are not edited by hand.

Currently no APK is present: the Android SDK is not installed (`flutter doctor` reports the Android toolchain unavailable), so no release build has been performed.

Once the Android SDK is available:

```powershell
cd CHARIVA\frontend
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\..\apk\chariva-1.0.0.apk
```

Install on a connected phone with `adb install -r chariva-1.0.0.apk`, or with `flutter install` from `CHARIVA/frontend/`.

Release builds currently use the Flutter debug signing config. Configure a production keystore before publishing to a store or hosting an APK download link.
