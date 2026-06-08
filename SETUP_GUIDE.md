# 🤖 JARVIS AI — Complete Setup Guide

## 📁 Project Folder Structure

```
jarvis_ai/
├── lib/
│   ├── main.dart                        # App entry point
│   ├── models/
│   │   ├── chat_message.dart            # Chat message model
│   │   ├── note_model.dart              # Notes model
│   │   └── todo_model.dart              # Todo model
│   ├── providers/
│   │   ├── app_provider.dart            # App state (battery, time, nav)
│   │   ├── chat_provider.dart           # Chat state management
│   │   ├── notes_provider.dart          # Notes state
│   │   └── todo_provider.dart           # Todos state
│   ├── screens/
│   │   ├── splash_screen.dart           # Boot animation
│   │   ├── home_screen.dart             # Main shell + bottom nav
│   │   ├── dashboard_screen.dart        # JARVIS dashboard
│   │   ├── chat_screen.dart             # AI chat + voice
│   │   ├── notes_screen.dart            # Notes CRUD
│   │   └── todo_screen.dart             # Task manager
│   ├── services/
│   │   ├── ai_service.dart              # Anthropic Claude API
│   │   ├── voice_service.dart           # STT + TTS
│   │   ├── app_launcher_service.dart    # Open apps via intents
│   │   └── device_service.dart          # Battery, time, network
│   ├── utils/
│   │   ├── theme.dart                   # Dark neon theme
│   │   ├── constants.dart               # API keys, prompts
│   │   └── database_helper.dart         # SQLite local DB
│   └── widgets/
│       ├── jarvis_orb.dart              # Animated JARVIS orb
│       ├── chat_bubble.dart             # Chat message bubble
│       ├── voice_waveform.dart          # Voice animation bars
│       ├── status_card.dart             # Dashboard status card
│       └── quick_actions.dart           # App launcher grid
├── android/
│   └── app/
│       ├── build.gradle
│       └── src/main/
│           └── AndroidManifest.xml      # All permissions
├── assets/
│   ├── images/
│   ├── animations/
│   └── sounds/
└── pubspec.yaml                         # All dependencies
```

---

## ⚙️ Step 1 — Prerequisites (Install These First)

### 1. Flutter SDK
```bash
# Download from: https://flutter.dev/docs/get-started/install
# Then add to PATH and verify:
flutter doctor
```

### 2. Android Studio
- Download: https://developer.android.com/studio
- Install Android SDK (API 34)
- Install an Android emulator OR use a real phone

### 3. VS Code (Recommended Editor)
- Install Flutter + Dart extensions

---

## 🔑 Step 2 — Add Your API Key

Open `lib/utils/constants.dart` and replace the placeholder:

```dart
static const String apiKey = 'YOUR_ANTHROPIC_API_KEY_HERE';
```

👉 Get your key from: https://console.anthropic.com

---

## 📦 Step 3 — Install Dependencies

```bash
# Navigate into the project folder
cd jarvis_ai

# Get all packages
flutter pub get
```

---

## 🗂️ Step 4 — Create Asset Folders

```bash
mkdir -p assets/images assets/animations assets/sounds
```

> **Note:** The app uses Material icons (built-in), so no external images are required to run.
> You can optionally add a custom icon at `assets/images/jarvis_icon.png`.

---

## ▶️ Step 5 — Run the App

### On Emulator
```bash
# Start emulator first from Android Studio, then:
flutter run
```

### On Real Android Phone
```bash
# Enable Developer Mode on your phone:
# Settings → About Phone → tap Build Number 7 times
# Then enable USB Debugging in Developer Options

# Connect phone via USB, then:
flutter devices        # verify your phone is detected
flutter run            # run on your phone
```

---

## 📱 Step 6 — Android Permissions

When you first open the app, it will ask for:

| Permission | Why Needed |
|---|---|
| 🎤 Microphone | Voice commands & speech recognition |
| 📷 Camera | Quick Camera launcher button |
| 🔔 Notifications | Reminders & alerts |
| 📦 App queries | Opening Telegram, YouTube, etc. |

**Grant all permissions** for the full JARVIS experience.

---

## 📦 Step 7 — Build APK

### Debug APK (for testing)
```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

### Release APK (for distribution)
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Split APKs (smaller size — recommended)
```bash
flutter build apk --split-per-abi
# Creates separate APKs for arm64, armeabi, x86_64
# Use: app-arm64-v8a-release.apk for most modern phones
```

---

## 🧠 Features Overview

### 🎤 Voice Commands
Say these to JARVIS:
```
"Open Calculator"       → Opens Calculator app
"Open Camera"          → Opens Camera
"Open Settings"        → Opens System Settings
"Open Telegram"        → Opens Telegram
"Open YouTube"         → Opens YouTube
"Open Chrome"          → Opens Chrome browser
"What time is it?"     → Tells current time
"What's my battery?"   → Reports battery level
"Are we online?"       → Checks internet connection
```

### 🤖 AI Chat
- Natural conversation in English, Hindi, Bangla
- Powered by Claude Sonnet (Anthropic)
- Full chat history saved in SQLite
- Offline fallback responses

### 📝 Notes
- Create, edit, delete notes
- Grid view with color-coded cards
- Persistent storage

### ✅ Tasks
- Priority levels (Low / Medium / High)
- Mark complete with swipe-to-delete
- Progress tracker

### 📊 Dashboard
- JARVIS animated orb
- Live battery, time, network status
- Quick app launcher
- Recent conversation history

---

## 🌐 Language Support

| Language | Voice Input | AI Response | TTS Output |
|---|---|---|---|
| English | ✅ en-US | ✅ | ✅ |
| Hindi | ✅ hi-IN | ✅ | ✅ |
| Bangla | ✅ bn-BD | ✅ | ✅ |

Switch language via the 🌐 icon in the chat header.

---

## 🛠️ Troubleshooting

### `flutter pub get` fails
```bash
flutter clean
flutter pub get
```

### Voice not working
- Make sure Microphone permission is granted
- Check that `speech_to_text` supports your Android version (API 21+)
- Some emulators don't support microphone — use a real phone

### App launches fail (YouTube, Telegram, etc.)
- The apps must be installed on the phone
- If not installed, it will try the web URL instead

### API not responding
- Check your API key in `constants.dart`
- Verify internet connection
- The app has an offline fallback mode for basic commands

### Build errors
```bash
flutter clean
cd android && ./gradlew clean && cd ..
flutter pub get
flutter run
```

---

## 📋 Dependencies Summary

```yaml
# AI
http: ^1.2.1                    # HTTP requests to Claude API

# Voice
speech_to_text: ^6.6.2          # Microphone → text
flutter_tts: ^4.0.2             # Text → voice

# State
provider: ^6.1.2                # State management

# Storage
sqflite: ^2.3.3+1               # Local SQLite database
shared_preferences: ^2.2.3      # Simple key-value storage

# UI
animate_do: ^3.3.4              # Fade/slide animations
avatar_glow: ^3.0.1             # Mic glow effect
animated_text_kit: ^4.2.2       # Text animations

# Device
battery_plus: ^6.0.3            # Battery level
connectivity_plus: ^6.0.5       # Network status
device_info_plus: ^10.1.0       # Device details

# Launchers
android_intent_plus: ^5.0.0     # Open Android apps
url_launcher: ^6.3.0            # Open URLs

# Utils
intl: ^0.19.0                   # Date formatting
uuid: ^4.4.0                    # Unique IDs
```

---

## 🎨 Customization

### Change App Name
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
android:label="YOUR APP NAME"
```

### Change AI Personality
Edit `lib/utils/constants.dart` → `systemPrompt` string.

### Change Theme Colors
Edit `lib/utils/theme.dart` → `JarvisTheme` class.

### Add More Voice Commands
Edit `lib/services/app_launcher_service.dart` → add new `if` blocks.

---

## ✅ Minimum Requirements

| Requirement | Value |
|---|---|
| Android Version | 5.0+ (API 21) |
| RAM | 2GB+ |
| Storage | 100MB |
| Internet | Required for AI (offline mode available) |
| Microphone | Required for voice |

---

*JARVIS AI — Built with Flutter + Claude AI*
