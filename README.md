# Waqt (ওয়াক্ত)

Ultra-fast, lightweight, offline-first Islamic companion app built with **Flutter** for **Android & iOS**.

## v1.0 Features
- **Offline Prayer & Jam'at Times:** Pure-Dart astronomical calculation (`adhan`) with Islamic Foundation Bangladesh defaults, Karachi, MWL, ISNA, Umm al-Qura, Egyptian & Singapore methods, and Hanafi/Shafi Asr options.
- **Local Mosque Jam'at Offsets:** Tap any prayer row to customize its local Jam'at (Iqamah) offset in minutes or toggle it off.
- **Sehri, Iftar & Additional Times:** Daily countdown hero, Sehri/Iftar windows, Sunrise, Duha, and Tahajjud.
- **All 64 Bangladesh Districts + Global Cities:** Instant offline picker (`assets/data/locations.json`) with zero GPS permission required.
- **Authentic Offline Duas (*Hisnul Muslim*):** Searchable, categorized Duas in Arabic, transliteration, English & Bangla with references and tap-to-count badges.
- **Qibla Compass & Haptic Tasbih:** Smooth `CustomPainter` compass with manual bearing fallback, plus a calm tap-anywhere Tasbih counter (`33`, `99`, `100`, `Free`).
- **English-First + Instant Bangla (`বাংলা`):** One-tap toggle persisted locally, including Bangla digits and Hijri month names.
- **Calm Light & AMOLED Dark Themes:** True black `#000000` option for OLED battery savings.
- **Reliable Local Notifications:** Rolling 7-day offline prayer notifications (`flutter_local_notifications`) for Android & iOS + OEM battery-saver guide for Xiaomi/Realme/Oppo/Samsung.

## Build & Run
```bash
flutter pub get
flutter analyze
flutter test

# Android release (split per ABI for smallest APK)
flutter build apk --release --split-per-abi
flutter build appbundle --release

# iOS release (requires macOS + Xcode)
flutter build ios --release
```

## Notes Before Store Release
- Replace the debug signing configuration in `android/app/build.gradle.kts` with your release keystore before uploading to Google Play.
- Replace the default launcher icons in `android/app/src/main/res/` and `ios/Runner/Assets.xcassets/` with your Waqt brand icon.
- Confirm your unique bundle/application ID (`com.waqt.app.waqt` currently set as starter ID).
