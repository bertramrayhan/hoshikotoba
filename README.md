# Hoshikotoba

Hoshikotoba is a personal Japanese vocabulary app built with Flutter. It syncs vocabulary from the [Hoshikotoba API](https://github.com/bertramrayhan/hoshikotoba-api), keeps a local copy on the device, and shows one random word on the Android home screen through a native widget.

The name combines *hoshi* (星, star) and *kotoba* (言葉, words): “star words”. The interface follows a quiet indigo night-sky theme, with aurora tones, a crescent moon, and small four-pointed stars.

<p align="center">
  <img src="docs/screenshots/widget.jpeg" width="45%" alt="Hoshikotoba widget on the home screen" />
</p>

<p align="center">
  <img src="docs/screenshots/home.jpeg" width="30%" alt="Home screen" />
  <img src="docs/screenshots/add-word.jpeg" width="30%" alt="Add Word screen" />
  <img src="docs/screenshots/settings.jpeg" width="30%" alt="Settings screen" />
</p>

## Features

- Vocabulary grouped by study chapter, with live word count and chapter range
- Search by Japanese word or Indonesian meaning, with an empty state when nothing matches
- Add and delete words, synced to the API and reflected immediately through Riverpod state
- Target words, the ones currently being memorized, marked with a soft pink dot
- Local JSON cache, so the vocabulary is readable offline
- Manual sync with last-synced time shown in Settings
- API base URL and API key stored in secure storage, editable in Settings
- Android home-screen widget showing one random word with its meaning, refreshed every 30 minutes and on tap
- Material Design 3 interface in Indonesian

## Screens

### Home

Lists vocabulary grouped by chapter. Each row shows the Japanese word and its Indonesian meaning. Tapping a word asks for confirmation, then deletes it from the API and the local cache.

### Add Word

A form for entering a Japanese word, its meaning, its chapter, and whether it is a memorization target. Saving writes to the API first, then updates the local cache and the home list without a restart.

### Settings

Holds the API base URL and API key, the last sync time, and a Sync Now button. Saving new connection settings reloads the vocabulary from the new source.

## Architecture

Hoshikotoba is split into three parts, each with one job:

| Part | Runs on | Job |
| --- | --- | --- |
| Hoshikotoba API | Server (FastAPI + PostgreSQL) | Store the vocabulary. The single source of truth. |
| Flutter app | Phone | Show, search, add, and delete words. Keep a local copy. |
| Android widget | Phone home screen (Kotlin) | Show one random word, refreshed every 30 minutes. |

The API exists because the vocabulary does not belong to one device. Words are added from study sessions outside the app as well, so they live in a database on a server, and the app is one client of that database. The app keeps a local copy for two reasons: it works offline, and the widget can read vocabulary from a file instead of making a network request every refresh.

```text
                 ┌─────────────────────────────┐
                 │  Hoshikotoba API            │
                 │  FastAPI + PostgreSQL       │
                 │  source of truth            │
                 └──────────────┬──────────────┘
                                │ HTTPS + X-API-Key
                                ▼
                 ┌─────────────────────────────┐
                 │  Flutter app                │
                 │  sync / add / delete        │
                 └──────────────┬──────────────┘
                                │ writes
                                ▼
                        hoshikotoba.json
                        (local cache file)
                           │            │
                    reads  │            │  reads
                           ▼            ▼
                    Flutter app    Android widget
                    (offline)      (Kotlin, no network)
```

### The API contract

The app expects a REST API with these endpoints, all protected by an `X-API-Key` header:

| Endpoint | Used for |
| --- | --- |
| `GET /words` | Sync: fetch the full vocabulary |
| `POST /words` | Add one word |
| `DELETE /words/{id}` | Delete one word |

A word is a JSON object:

```json
{
  "id": 42,
  "word": "でんしゃ",
  "reading": null,
  "meaning": "kereta",
  "chapter": 5,
  "is_target": true,
  "note": null
}
```

The server owns the rules: word and meaning are required, chapter is a number from 1 to 150, and the same word cannot exist twice in one chapter. The app trusts the server's answer and shows its error when a rule is broken. Any backend that speaks this contract works; the reference implementation is the [Hoshikotoba API](https://github.com/bertramrayhan/hoshikotoba-api).

### Data flow

Sync pulls the full list from `GET /words` and overwrites the local cache file, stamping it with the sync time. Adding and deleting go to the server first; only after the server confirms does the app update the cache file and its state. If the phone is offline, the change fails and neither side moves, so the local copy can never drift from the server. The next sync replaces the local copy wholesale, which also picks up words added from outside the app.

The widget never touches the network. Every 30 minutes Android wakes the Kotlin provider, which reads the cache file, picks a random word, and redraws. Tapping the widget refreshes it immediately on launchers that support that.

### Inside the app

- `Vocabulary` is the Dart model for one word.
- `VocabularyCache` pairs the word list with the time it was synced. The provider state is the whole cache, because the list and its sync time are one package of data.
- `vocabularyProvider` (Riverpod) holds the cache. Screens watch it, so adds and deletes appear everywhere without a restart.
- `VocabularyService` talks to the API. It receives the base URL and API key when constructed.
- `VocabularyStorageService` reads and writes `hoshikotoba.json` in the application documents directory.
- `SettingsService` stores the base URL and API key with `flutter_secure_storage`. The key is entered in the app and never lives in the repository.
- `HoshikotobaWidgetProvider` is a native Kotlin `AppWidgetProvider`. It reads `app_flutter/hoshikotoba.json` from the app data directory, the same file the Flutter side writes.

## Tech stack

- Flutter and Dart
- Riverpod for state management
- Material Design 3
- `http` for API requests
- `flutter_secure_storage` for the API key
- `path_provider` for the local cache file
- `intl` for Indonesian date formatting
- Kotlin for the Android home-screen widget

## Getting started

### Prerequisites

- Flutter SDK
- An Android device or emulator
- A running Hoshikotoba API with an API key

### 1. Clone the repository

```bash
git clone https://github.com/bertramrayhan/hoshikotoba.git
cd hoshikotoba
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run the app

```bash
flutter run
```

### 4. Connect the API

Open Settings in the app, enter the API base URL and API key, and save. The vocabulary syncs and is cached locally from then on. The key never lives in the repository or in a config file.

For daily use, install a release build:

```bash
flutter run --release
```

## Project structure

```text
lib/
├── main.dart
├── models/
│   ├── vocabulary.dart
│   └── vocabulary_cache.dart
├── providers/
│   └── vocabulary_provider.dart
├── screens/
│   ├── home_screen.dart
│   ├── add_word_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── settings_service.dart
│   ├── vocabulary_service.dart
│   └── vocabulary_storage_service.dart
├── theme/
│   ├── app_colors.dart
│   └── app_theme.dart
└── widgets/
    ├── app_screen.dart
    ├── app_snackbar.dart
    ├── gradient_button.dart
    ├── labeled_dropdown_button.dart
    ├── labeled_text_field.dart
    ├── vocabulary_list_item.dart
    └── widget_settings_row.dart

android/app/src/main/
├── kotlin/com/example/hoshikotoba/
│   ├── MainActivity.kt
│   └── HoshikotobaWidgetProvider.kt
└── res/
    ├── drawable/          widget background, constellation, moon, target dot, app icon
    ├── layout/            widget layout
    ├── mipmap-anydpi-v26/ adaptive icon definition
    └── xml/               widget metadata
```

## Roadmap

- Chapter options derived from the vocabulary itself, plus the next chapter
- Reading and note fields on the Add Word form
- Friendlier error messages for duplicate words
- Widget preferences wired up: refresh interval and weighted word selection
- A small star on the widget that lights up while a vocabulary quiz is unanswered
- A garden widget that grows with answered quizzes

## Related project

- [Hoshikotoba API](https://github.com/bertramrayhan/hoshikotoba-api), the FastAPI and PostgreSQL backend that stores the vocabulary.

## License

This project is available under the [MIT License](LICENSE).