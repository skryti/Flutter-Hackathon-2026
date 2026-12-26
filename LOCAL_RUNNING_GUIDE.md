# Wordkeep — Local Running Guide (Windows PowerShell & VS Code)

This guide explains how to run **Wordkeep** locally on Windows using **VS Code** and **PowerShell**, verify that the Flutter frontend talks to the Serverpod backend + local PostgreSQL database, run tests, and stop/restart cleanly.

---

## 1. Which VS Code Terminal Folders to Open

Keep two separate terminals open in VS Code (or switch directories explicitly):

| Purpose | Folder Path |
|---|---|
| **Repository Root** (workspace `flutter pub get`) | `e:\PROJECTS\College projects\ServerPod-Hackathon` |
| **Backend Terminal** (Serverpod server, migrations, `dart test`) | `e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_server` |
| **Frontend Terminal** (Flutter Web app, `flutter test`) | `e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_flutter` |

---

## 2. Local Development vs. Production (Serverpod Cloud)

**Local development NEVER touches production.** Your local setup uses separate config files, local ports, and an embedded PostgreSQL database on your machine.

| Setting | Local Development (`development`) | Production (Serverpod Cloud — Do Not Touch Locally) |
|---|---|---|
| **Server Config** | `hello_serverpod_server/config/development.yaml` | `hello_serverpod_server/config/production.yaml` + Cloud env |
| **Cloud Project** | N/A (runs locally) | `flutter-hackathon-2026` (`scloud.yaml` `projectId: "harshabcd9"`) |
| **API Server URL** | `http://localhost:8080` | Managed Serverpod Cloud HTTPS domain |
| **Insights / Web URL** | Insights: `http://localhost:8081` · Web: `http://localhost:8082` | Managed Serverpod Cloud HTTPS domains |
| **Frontend `apiUrl`** | `hello_serverpod_flutter/assets/config.json` (`http://localhost:8080`) | Served dynamically at `/assets/assets/config.json` |
| **PostgreSQL** | Embedded PostgreSQL on `localhost:8090`, database `hello_serverpod`, user `postgres`, data in `.serverpod/development/pgdata` | Managed Cloud PostgreSQL (`SERVERPOD_PASSWORD_database`) |
| **Secrets** | Gitignored `hello_serverpod_server/config/passwords.yaml` | Serverpod Cloud secrets (`scloud password set ...`) |

> **Important:** Automated server tests use `hello_serverpod_server/config/test.yaml` (ephemeral ports `0`, database `hello_serverpod_test` on `localhost:8090`, data in `.serverpod/test/pgdata`).

---

## 3. Configure Local Secrets (`passwords.yaml` Template)

`hello_serverpod_server/config/passwords.yaml` is **gitignored** (and ignored by `.scloudignore`) so secrets never enter Git or Cloud deploys. Never commit real passwords or API keys, and **never** put `geminiApiKey` in `hello_serverpod_flutter/` or `hello_serverpod_client/`.

Create or edit `hello_serverpod_server/config/passwords.yaml` using this placeholder-only template and replace every `<...>` placeholder with your own local values:

```yaml
# Local-only secrets for Serverpod (gitignored).
# NEVER commit real secrets or copy geminiApiKey into Flutter/client code.

shared:
  database: '<your-local-postgres-password>'
  serviceSecret: '<your-random-service-secret-at-least-20-chars>'
  jwtHmacSha512PrivateKey: '<your-random-hmac-sha512-secret-at-least-32-chars>'
  jwtRefreshTokenHashPepper: '<your-random-refresh-pepper-at-least-10-chars>'
  emailSecretHashPepper: '<your-random-email-pepper-at-least-16-chars>'
  geminiApiKey: '<your-google-gemini-api-key>'

development:
  database: '<your-local-postgres-password>'

test:
  database: '<your-local-test-postgres-password>'
```

### Secret Notes
- `jwtRefreshTokenHashPepper` must be **at least 10 characters** long.
- `geminiApiKey` stays strictly on the backend (`hello_serverpod_server`). If `geminiApiKey` is left as a placeholder or unset in `passwords.yaml`, the backend also checks the `GEMINI_API_KEY` environment variable.
- Without a valid Gemini key, cached/seeded words (such as Word of the Day and curated quiz challenges) still work, while uncached live Gemini word lookups will return a clear `missing_api_key` message instead of fake meanings.

---

## 4. Step-by-Step: Start Locally

### Step 1: Install Workspace Dependencies (One-Time / After Pull)
In the **Repository Root** terminal:
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon"
flutter pub get
```

### Step 2: Start Local PostgreSQL & Serverpod Backend
In the **Backend Terminal** (`hello_serverpod_server`):
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_server"
serverpod start --apply-migrations
```

What this does automatically:
1. Starts Serverpod `4.2.0`'s **embedded PostgreSQL** on `localhost:8090` (database `hello_serverpod`, data stored in `.serverpod/development/pgdata`). You do not need a separate Docker or system Postgres install unless port `8090` is already taken.
2. Applies all database migrations cleanly (preserving the starter migration and `idea` table plus all Wordkeep tables).
3. Starts the Serverpod API server on `http://localhost:8080`, Insights on `http://localhost:8081`, and Web server on `http://localhost:8082`.
4. By default (`hello_serverpod_server/pubspec.yaml` has `auto_launch: true`), `serverpod start` also acts as a companion runner and can launch the Flutter app automatically.

*(Fallback if you ever need to apply migrations manually while Postgres is running:)*
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_server"
dart run bin/main.dart --apply-migrations --role=maintenance
```

### Step 3: Start / Run the Flutter Web Frontend
If the companion runner did not already launch Chrome, or you want to run Flutter Web directly in its own terminal, open the **Frontend Terminal** (`hello_serverpod_flutter`):
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_flutter"
flutter run -d chrome
```

- By default, `hello_serverpod_flutter/assets/config.json` points to `http://localhost:8080`.
- You can also override the server URL explicitly if needed:
  ```powershell
  flutter run -d chrome --dart-define=SERVER_URL=http://localhost:8080/
  ```
- If you are using the Serverpod MCP runner workflow (`serverpod runner start`), you can launch the Flutter target (`lib/driver.dart`) via `spawn_flutter_app`.

---

## 5. Verify Frontend-to-Backend Connection

Once both backend and frontend are running:

1. **Check the API Server:**
   Open `http://localhost:8080` in your browser (or check the backend terminal for `Server listening on port 8080`).
2. **Test Guest Word Lookup in Explore:**
   - Open the Wordkeep Flutter app in Chrome.
   - Search a word in **Explore** (e.g., `serendipity`, or any English word such as `ephemeral` or `eloquent`).
   - Confirm that the 3D hero, pronunciation/IPA, Hindi meaning + transliteration, meanings, synonyms/antonyms/related words, and contextual examples load from the backend.
   - Search the same word a second time with different casing/spaces (e.g., `  SERENDIPITY  `) — it returns instantaneously from the local PostgreSQL cache (`WordEntry`).
3. **Test Sign-Up & Local Email Verification Code (No SMTP Required):**
   - Click **Sign In** (bottom of the left Navigation Rail on desktop, or top bar on mobile, or when clicking **Save** / opening **Collection**).
   - Switch to **Create Account** and enter an email + password, then submit.
   - Because no SMTP email provider is configured in local development, Serverpod logs the verification code directly in your **Backend Terminal** (`serverpod start` console / server logs) in this format:
     ```text
     [Wordkeep Dev Email] Registration verification code for you@example.com: 123456
     ```
   - Copy that verification code from the backend terminal, paste it into the verification step in the Flutter app, and finish registration.
   - Save a word, add a note in **Collection**, play **Game Lab**, and refresh the page — your session and PostgreSQL data remain intact.

---

## 6. Run Static Checks & Automated Tests

### Backend & Client Analysis + Tests (`hello_serverpod_server` & `hello_serverpod_client`)
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_client"
dart analyze

cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_server"
dart analyze
```

Run server unit tests (no database required):
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_server"
dart test -x integration
```

Run full server unit + PostgreSQL integration tests (requires local PostgreSQL / Serverpod test DB environment):
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_server"
dart test
```

### Frontend Analysis & Widget Tests (`hello_serverpod_flutter`)
```powershell
cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_flutter"
flutter analyze
flutter test
```

---

## 7. Stop and Restart Cleanly (Without Wiping Your Database)

### Stopping Cleanly
- **If running interactively with `serverpod start`:** Focus the backend terminal and press **`Q`** (or `Ctrl+C` once and wait for graceful shutdown).
- **If running Flutter Web via `flutter run -d chrome`:** Focus the frontend terminal and press **`q`**.
- **If running via `serverpod runner start`:**
  ```powershell
  cd "e:\PROJECTS\College projects\ServerPod-Hackathon\hello_serverpod_server"
  serverpod runner stop
  ```

### Restarting Without Losing Saved Words
Your local PostgreSQL data lives in `hello_serverpod_server/.serverpod/development/pgdata`. **Do not delete `.serverpod/`** unless you intentionally want to wipe your local database.

To restart cleanly:
1. In `hello_serverpod_server`:
   ```powershell
   serverpod start --apply-migrations
   ```
2. In `hello_serverpod_flutter` (if not auto-launched by `serverpod start`):
   ```powershell
   flutter run -d chrome
   ```
3. Re-open the app — your signed-in session, saved words, notes, search history, discovery history, and quiz stats will still be there.
