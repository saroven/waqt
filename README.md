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

## Glass UI & New Tools
- **Glass Design:** Frosted cards, sheets, app bars and floating navigation over a soft aurora backdrop, with four accent colours. *Settings → Glass effects* turns it off for a solid look, slower phones or true AMOLED black.
- **Living Sky Hero:** The Today card follows the time of day, with the sun or moon moving along its arc.
- **Insights:** One-tap prayer logging, streaks, a 35-day heatmap, per-prayer rates and achievements.
- **Search:** One offline search across Duas, Surah ayahs, Hadith, the 99 Names and tools.
- **Hijri Calendar & Zakat:** Key dates, white-day fasts, and a Nisab-aware Zakat calculator in bhori or grams.
- **Ayah Bookmarks & Backup:** Continue reading where you stopped, and move all your data to another phone with a backup file.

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

## Android Release Signing (Persistent)
- GitHub Actions signs every release APK using the repository secrets `WAQT_KEYSTORE_BASE64`, `WAQT_KEYSTORE_PASSWORD`, `WAQT_KEY_ALIAS`, and `WAQT_KEY_PASSWORD` (no keystore or password is ever committed to git).
- For local signed builds, place your keystore at `android/app/waqt-release.jks` and create `android/key.properties` (both are gitignored).
- Replace the default application/bundle ID (`com.waqt.app.waqt`) before Play Store submission if you want a custom ID.
