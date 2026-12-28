# VocabExplore

An editorial vocabulary-learning web app built end-to-end in **Dart** with **Flutter Web** and **Serverpod 4.2.0**—turning plain dictionary lookups into clear meanings, spoken pronunciation, concise Hindi nuance, personal collections, quizzes, and a daily activity heatmap.

**Live App:** https://flutter-hackathon-2026.serverpod.space/ · **GitHub:** https://github.com/skryti/Flutter-Hackathon-2026

> **For Hackathon Judges & Reviewers:** Click **Sign In → Explore Demo Mode** (the highlighted Tomato-Vermilion button inside the preview card) to jump straight into an isolated, pre-populated session with sample saved words, search history, discovery records, and quiz stats—no signup or email required.

---

## Features

* **Explore & Word of the Day:** Search English words for clear definitions, IPA phonetics, concise Hindi meaning, tone/usage context, clickable related words, and a daily **Word of the Day** card.
* **2-Tier Pronunciation Audio (`Listen`):** Plays real dictionary MP3 audio when available and automatically falls back to the browser's built-in **Web Speech API (`window.speechSynthesis`)** when a recording is missing or blocked.
* **Collection & Search History:** Standout animated **Save to Collection** button (with hover/pop motion and click burst), personal word notes, Reading Companion tracking, and chronological **Search History** with individual row deletion plus bulk **Clear History**.
* **Discover & Game Lab:** Browse and triage new vocabulary in **Discover**, and practice with interactive vocabulary quizzes and streak tracking in **Game Lab**.
* **Activity Calendar (5th Tab):** A GitHub-style green heatmap tracking daily app activity (searches, saves, discoveries, and games). Hovering over a date shows **only words saved to Collection on that day** (never search history).
* **Light & Color-Inverted Dark Mode:** Switch between the warm editorial light palette (Cobalt `#18367A`, Alabaster `#F7F4EE`, Buttercream `#F8E8AA` / `#F6DC83`, Tomato-Vermilion `#D94E3B`) and a deep-cobalt/buttercream color-inverted **Dark Mode** using the pill toggle right beside the daily word pill.
* **Playful Easter Egg:** Click the red **`V` badge** (or return to **Explore** from another tab) for a 3D falling-alphabet animation.

---

## Authentication & Isolated Demo Mode

* **Serverpod Cloud Email Auth (`ServerpodCloudEmailIdpConfig`):**
  * The Account modal opens on **Sign Up** by default with **`Send Verification Code on Email`**.
  * Supports **8-character** sign-up verification codes → password creation, **Email + Password** sign-in, **6-digit numeric** one-time email login codes (OTP), and **8-character** password reset codes.
  * **Production vs. Local:** On Serverpod Cloud, verification emails are sent strictly to the address entered by the visitor (check **Spam / Promotions** if not in Primary). In local `development` mode, codes are printed directly in the Serverpod server terminal instead of sent over email.
* **Demo Mode (`DemoSessionState`):** Runs completely in memory with pre-seeded sample data (5 saved words, 4 search history items, plus discovery history and quiz stats). Edits stay local to the session without polluting PostgreSQL and clear cleanly on **Exit Demo** or real sign-in.

---

## Tech Stack

* **Frontend:** Flutter Web, Dart (responsive desktop sidebar & mobile bottom navigation, Light/Dark editorial themes, animations, Activity Calendar, conditional web-safe audio interop)
* **Backend & Hosting:** Serverpod **4.2.0**, auto-generated typed Dart client (`hello_serverpod_client`), Serverpod Cloud (`scloud`)
* **Database:** PostgreSQL (user-scoped saved words, search history, discovery records, quiz stats, and activity calendar data)
* **AI Context:** Google Gemini API (`gemini-3.5-flash-lite`) via Google AI Studio, called from the Serverpod server so API keys stay off the client
* **Audio:** Dictionary MP3 playback with automatic browser `window.speechSynthesis` fallback

---

## Project Structure

```text
.
├── hello_serverpod_flutter/   # Flutter Web app (UI, themes, Demo Mode, TTS audio)
├── hello_serverpod_server/    # Serverpod 4.2.0 backend, DB models, endpoints, web/app/ bundle
└── hello_serverpod_client/    # Auto-generated typed Dart client shared with Flutter
```

### Key Server Endpoints

* **Public:** Word lookup & AI context (`WordEndpoint`), discovery feed (`DiscoveryEndpoint`), quizzes (`QuizEndpoint`)
* **Authenticated (user-scoped):** Saved words, notes & search history (`CollectionEndpoint`), reading companion books (`BookEndpoint`), and Serverpod Cloud Email OTP/password endpoints

---

## Run Locally

### Prerequisites
* Flutter SDK & Dart SDK
* Serverpod CLI (`serverpod`) and Serverpod Cloud CLI (`scloud`, for deployment)
* Google AI Studio Gemini API key

### Setup & Start
1. Add your Gemini API key inside `hello_serverpod_server/config/passwords.yaml` (never commit real secrets).
2. **Terminal 1 — Backend:**
   ```powershell
   cd hello_serverpod_server
   serverpod start --no-flutter
   ```
3. **Terminal 2 — Flutter Web Frontend:**
   ```powershell
   cd hello_serverpod_flutter
   flutter pub get
   flutter run -d chrome
   ```

*(In local development, email OTP and verification codes appear in Terminal 1.)*

---

## Build & Deploy (Serverpod Cloud)

1. Rebuild the Flutter Web bundle into `hello_serverpod_server/web/app/`:
   ```powershell
   cd hello_serverpod_server
   serverpod run flutter_build
   ```
2. Deploy to Serverpod Cloud:
   ```powershell
   scloud deploy flutter-hackathon-2026
   ```

---
