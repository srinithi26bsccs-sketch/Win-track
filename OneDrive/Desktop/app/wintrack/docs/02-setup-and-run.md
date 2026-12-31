# 02 — Setup & Run Instructions

All commands are PowerShell on Windows. The Flutter SDK is installed but was
not on PATH; the setup appended it to your **user** PATH. **Open a new terminal**
(or restart VS Code) before using `flutter` / `dart` / `adb` directly. In the
meantime the full path is:

```powershell
$flutter = "C:\Users\kssri\AppData\Local\flutter\bin\flutter.bat"
```

---

## A. WinTrack Flutter client

Location: `C:\Users\kssri\OneDrive\Desktop\app\wintrack\mobile_flutter`

```powershell
cd C:\Users\kssri\OneDrive\Desktop\app\wintrack\mobile_flutter

flutter pub get
flutter analyze
flutter test

# Web:
flutter run -d chrome --web-port=8090

# Android:
flutter run
```

The app currently shows the six-tab shell (Dashboard, Achievements, Evidence,
Skills, Reports, Settings) with placeholder screens. It uses
`package:material_ui/material_ui.dart` because this machine's Flutter SDK
marks `package:flutter/material.dart` as deprecated in favor of
`package:material_ui/material_ui.dart`.

### Android emulator (none installed yet)

`adb devices` is empty and the SDK has no `emulator/` or `system-images/`.
Either:

1. Connect a physical phone with Developer options → USB debugging, or
2. Install an emulator image:

```powershell
sdkmanager "emulator" "system-images;android-36;google_apis;x86_64"
avdmanager create avd -n wintrack -k "system-images;android-36;google_apis;x86_64"
emulator -avd wintrack
```

When the app later calls the API from the Android emulator, use
`http://10.0.2.2:4000` (the emulator's alias for the host's `localhost`), not
`http://localhost:4000`.

---

## B. WinTrack Node.js API

Location: `C:\Users\kssri\OneDrive\Desktop\app\wintrack\backend_node`

```powershell
cd C:\Users\kssri\OneDrive\Desktop\app\wintrack\backend_node

npm install            # verified: 88 packages, exit 0
copy .env.example .env # optional now; required for database routes

npm run dev            # node --watch, http://localhost:4000
# or: npm start
```

Verify without leaving the terminal:

```powershell
node scripts\smoke.mjs
```

Endpoints available in the skeleton:

| Method | Path | Behavior |
|---|---|---|
| GET | `/` | API name/version |
| GET | `/api/health` | Liveness + whether `DATABASE_URL` is configured |
| GET | `/api/health/db` | Runs `SELECT 1` (503 until PostgreSQL is configured) |

The server boots without a database; only DB-backed routes fail with a clear
`DB_NOT_CONFIGURED` error.

---

## C. PostgreSQL database (not installed yet)

Full details: `..\database\README.md`. Short version:

```powershell
# 1. Install PostgreSQL 16/17 from https://www.postgresql.org/download/windows/
#    (Command Line Tools included). Remember the postgres password.

# 2. Create role + database:
psql -U postgres -c "CREATE ROLE wintrack WITH LOGIN PASSWORD 'wintrack';"
psql -U postgres -c "CREATE DATABASE wintrack OWNER wintrack;"

# 3. Point the API at it:
#    edit backend_node\.env ->
#    DATABASE_URL=postgresql://wintrack:wintrack@localhost:5432/wintrack

# 4. Run migrations:
cd C:\Users\kssri\OneDrive\Desktop\app\wintrack\backend_node
npm run migrate
```

Migrations: `database/migrations/001_init.sql` (full schema) and
`002_seed_skills.sql` (12 built-in skills). The runner records applied files in
a `schema_migrations` table and wraps each file in a transaction.

> **SQLite alternative:** if you want zero-install local storage instead, the
> guide's architecture changes — see the decision record in
> [`03-architecture-and-plan.md`](03-architecture-and-plan.md#decision-record).
> Any SQLite work belongs in `wintrack/`.

---

## D. Useful environment facts

- Node `v26.15.1`, npm `11.21.3` — already on PATH.
- Git identity is configured globally; the remote is the Win-track GitHub repo.
- The Git root is `C:\Users\kssri` (home directory). Always run Git with an
  explicit pathspec from `C:\Users\kssri` (e.g.
  `git add OneDrive/Desktop/app/wintrack`) — **never `git add .` at the home
  root**.
- OneDrive syncs the Desktop folder. If Gradle/Flutter builds hit file-lock or
  path-length issues, pause OneDrive sync or move a copy of `wintrack/` to a
  short path such as `C:\dev\wintrack`.

---

## E. Test / build matrix for each guide commit

| Check | Command (in the right folder) |
|---|---|
| Flutter static analysis | `flutter analyze` |
| Flutter unit/widget tests | `flutter test` |
| Flutter web build | `flutter build web` |
| Flutter APK | `flutter build apk --release` |
| Node syntax/boot check | `node scripts/smoke.mjs` |
| Database schema | `npm run migrate` then `psql -d wintrack -c "\dt"` |

Later commits add `flutter test` coverage for screens and Node API tests
(e.g. `node --test` + a test database) per guide Commit 28.
