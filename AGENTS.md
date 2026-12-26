# Flutter & Serverpod project

This project is a Flutter app (frontend) backed by a Serverpod server (backend). Always build the app's backend with Serverpod.

## Wordkeep Application Overview

We are building **Wordkeep** ("Personal Vocabulary Builder & Word Journal"), a full-stack vocabulary learning and word-journal application built with Flutter and Serverpod `4.2.0`.

### Backend Architecture (`hello_serverpod_server/`)
- **Endpoints (`lib/src/endpoints/`):**
  - `WordEndpoint` (`word_endpoint.dart`): Word search (`searchWord`), lookup by ID (`getWordById`), and curated starter `getWordOfTheDay`.
  - `CollectionEndpoint` (`collection_endpoint.dart`, `requireLogin => true`): Per-user saved words CRUD (`saveWord`, `saveWordByName`, `removeSavedWord`, `updateNote`, SQL-joined `getSavedWords` with search/POS/source filter/sort/pagination), `getSearchHistory`, and `clearSearchHistory`.
  - `DiscoveryEndpoint` (`discovery_endpoint.dart`): Random curated/AI-enriched word spotlight (`getRandomWord`) isolated from Search History, plus `setDiscoveryAction` and `getDiscoveryHistory`.
  - `QuizEndpoint` (`quiz_endpoint.dart`): "Upgrade Your Word" quiz (`getNextChallenge`, `submitAnswer`, `getQuizStats`, `getUpgradeCheatSheet`) backed by seeded challenges and `QuizGenerationService`.
  - `BookEndpoint` (`book_endpoint.dart`, `requireLogin => true`): Phase 2 Reading Companion CRUD (`createBook`, `listBooks`, `attachWordToBook`, `getBookWords`).
  - `IdeaEndpoint` (`lib/src/ideas/idea_endpoint.dart`): Preserved starter endpoint/table compatibility alongside existing migrations.
- **3-Layer Lookup Pipeline (`lib/src/services/word_lookup_service.dart`):**
  1. **Layer 1 (PostgreSQL Cache):** Normalizes input (`trim().toLowerCase()`) and checks `WordEntry` (`word_entry` table) for zero-HTTP cache hits.
  2. **Layer 2 (Free Dictionary API):** Queries `https://api.dictionaryapi.dev/api/v2/entries/en/<word>` via `FreeDictionaryClient` for IPA, pronunciation audio URL, and definitions.
  3. **Layer 3 (Gemini AI Enrichment):** Calls Gemini (`GeminiEnrichmentProvider`) using backend-only `geminiApiKey` (`config/passwords.yaml` or `GEMINI_API_KEY`) to produce structured meanings, concise Hindi + transliteration, synonyms, antonyms, easier alternatives, related words, examples, and usage/tone/confused-words notes, persisted to PostgreSQL.
- **Authentication (`lib/src/auth/`, `lib/server.dart`):**
  - Uses Serverpod `4.2.0` `serverpod_auth_idp` (Email + JWT) via `EmailIdpEndpoint` and `RefreshJwtTokensEndpoint` configured with `JwtConfigFromPasswords()` and `EmailIdpConfigFromPasswords(...)`.
  - In local development without SMTP, verification codes are logged to stdout and Serverpod logs (`[Wordkeep Dev Email] ...`).
  - Explore, Discover, and Game Lab work for guests without blocking `runApp`; Collection, personal history, saving words, and persisted quiz stats require sign-in.

### Frontend Architecture (`hello_serverpod_flutter/`)
- **Theme & Motion (`lib/src/theme/lexicon_theme.dart`, `lib/src/widgets/lexicon_hero.dart`):** `"Lexicon Atelier"` light editorial palette (parchment, obsidian ink, vermilion terracotta, emerald sage, antique brass) with `Fraunces` / `Plus Jakarta Sans` / `JetBrains Mono` typography and a `CustomPainter` + `Matrix4` 3D `"Lexicon Prism & Word Atlas"` hero (with compact 2.5D mobile fallback and `disableAnimations` support).
- **Navigation Shell & 4 Sections (`lib/src/shell/wordkeep_shell.dart`, `lib/src/screens/`):** Responsive Navigation Rail (`>= 760px`) / bottom `NavigationBar` (`< 760px`) across **Explore**, **Collection**, **Discover**, and **Game Lab**, backed by `VocabularyRepository` and `PronunciationPlayer` abstractions in `lib/src/data/` and `lib/src/core/`.

The server and Flutter app run under the Serverpod runner, a background process per server package. The user attaches to it with `serverpod start`. There is no need to check if the server is running: make the changes and call the `serverpod` MCP tools as needed. If the server is not running, an informative error message will be received from the MCP server. Then call `tail_runner_logs` to learn whether it is still starting or why it stopped. If nothing is running, start it with `serverpod runner start` in `hello_serverpod_server`, which returns once the server is up and leaves it running for the user to attach to. If it fails, fix the cause it reports (a build error, a port held by another process, Docker) instead of retrying; only a `serverpod runner start` your shell killed on a timeout is run again, since the runner keeps starting. Flutter apps declared with `auto_launch` launch once the user attaches; launch any app before that with the MCP tool `spawn_flutter_app`. Leave the runner running, and run `serverpod runner stop` only when asked.

While running, the runner watches for file changes to run incremental code generation and hot reload both the server and the Flutter app. `serverpod runner status` prints its state and the server addresses, which are not always the configured ports when another Serverpod runner on the machine holds them.

Calling `serverpod generate` directly is not needed, but might be useful to troubleshoot when an incremental generation fails.

ALWAYS use the MCP server instead of the command line for the tasks below. The `serverpod runner` commands are the exception: they manage the stack itself. Use the MCP server to:

- `tail_server_logs` to read logs from the server.
- `tail_runner_logs` to read the output of the runner itself (code generation, compilation, Docker, raw server output). The only tool that also works while the server is starting or after it stopped.
- `tail_flutter_logs` to read the raw stdout/stderr of the Flutter app.
- `hot_reload` / `hot_restart` to reload or restart the server and the Flutter app. ALWAYS call `hot_restart` after doing changes in the Flutter app that may not work with normal hot reload (which is automatically applied).
- `spawn_flutter_app` to start a Flutter app declared under `serverpod: flutter_apps:` in the server `pubspec.yaml`.
- `get_flutter_app_dtd` (Dart tooling daemon) for connecting to the app through the `dart` MCP.

NEVER edit generated code. The server's `lib/src/generated/` directory and the whole `hello_serverpod_client` package are rewritten by the code generator. Change the `.spy.yaml` models, the endpoints, or `lib/server.dart` instead.

Only when the MCP is not available or `serverpod runner start` cannot bring the server up, fall back to the CLI in the server package:

- `serverpod generate` to regenerate the client and the generated server code.

Checklist after doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (CLI)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically). Will also hot restart Flutter app
- Run tests, if applicable (`dart test` in the server package)
- Check `serverpod` MCP `tail_server_logs` and `tail_flutter_logs` for any issues.

If the user asks you to test the app:

1. Use `get_flutter_app_dtd` (`serverpod` MCP) to get the Flutter app's DTD
2. Pass the DTD to `connect_dart_tooling_daemon` (`dart` MCP) to connect to the app
3. Use `flutter_driver` (`dart` MCP) to navigate through the app

The app is launched from `hello_serverpod_flutter/lib/driver.dart`, which starts the Flutter driver extension with text entry emulation turned off so the app stays usable by hand. To let the driver type, set `enableTextEntryEmulation: true` there and `hot_restart` the app.
