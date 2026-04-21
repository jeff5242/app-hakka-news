# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

客新聞 (Hakka News) — a Flutter mobile app for 財團法人客家公共傳播基金會 (HPCF). Combines news reading, AI Hakka-language TTS, topic voting, and Hakka Radio podcast streaming.

## Tech Stack

- **Framework**: Flutter (iOS 15.0+ / Android API 26+)
- **News data**: WordPress REST API from `hakkanews.tw`
- **Radio data**: 講客廣播 API from `api.hakkaradio.org.tw`
- **Auth**: LINE Login + Google Sign-In (SSO only, no SMS verification)
- **Push**: Firebase Cloud Messaging (FCM) with topic-based subscriptions
- **Admin panel** (future): Vue 3 + Element Plus

## Build & Run Commands

```bash
flutter pub get              # install dependencies
flutter run                  # run on connected device/emulator
flutter run --release        # run release build
flutter build apk            # build Android APK
flutter build ios            # build iOS (requires Xcode)
flutter test                 # run all tests
flutter test test/unit/       # run unit tests only
flutter analyze              # static analysis / lint
flutter gen-l10n             # generate localization files
```

## Architecture

The app follows a feature-first structure with shared core libraries:

```
lib/
├── core/           # shared: theme, constants, network, auth, storage
├── features/
│   ├── auth/       # LINE + Google SSO login, guest mode
│   ├── news/       # WP REST API news list, detail, AI TTS playback
│   ├── radio/      # Hakka Radio categories, player, background playback
│   ├── vote/       # polls list, voting, result charts
│   └── more/       # profile, bookmarks, settings, push prefs, donations
├── widgets/        # reusable UI components
└── main.dart
```

### Key Data Sources

| Source | Base URL | Purpose |
|--------|----------|---------|
| WordPress REST API | `https://hakkanews.tw/wp-json/wp/v2` | News posts, categories, tags, media |
| 講客廣播 API | `https://api.hakkaradio.org.tw` | Radio categories, programs, MP3 streams |
| Self-hosted backend | TBD | Auth, voting, bookmarks, push preferences |

### Design Tokens

- Primary color (客家橘): `#F26522`
- Background (暖灰): `#F8F7F4`
- Corner radius: 12–16px
- Typography: SF Pro (iOS) / Noto Sans CJK (Android)

## API Notes

- Always use `?_embed` when fetching WP posts to inline author, categories, and featured image data — avoids N+1 requests.
- WP pagination info comes from response headers `X-WP-Total` and `X-WP-TotalPages`, not the JSON body.
- Radio MP3 playback requires HTTP 206 Range Request support for seekable progress bar.
- All user-facing text should support Traditional Chinese (zh-TW).

## Specification

- Overview & API spec: `docs/客新聞App_技術規格書_v1.md`
- Detailed module spec: `docs/模組細化規格書_v1.md`
- Loop execution plan: `docs/Loop執行計畫書_v1.md`
