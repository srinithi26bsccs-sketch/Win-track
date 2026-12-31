# 01 — Project Audit Report (WinTrack Commit 01)

- **Date:** 2026-12-31
- **Auditor:** OpenCode (read-only inspection; verification builds ran in a temp copy)
- **Workspace:** `C:\Users\kssri\OneDrive\Desktop\app`
- **Guide:** `WinTrack_Flutter_NodeJS_PostgreSQL_Development_Guide.pdf` (7 pages, 29 commit prompts)

---

## 1. Executive summary

The machine has a healthy Flutter/Android/Node toolchain (Flutter was simply
missing from PATH). The existing repository contains **one working Flutter
application, `rainwater_calculator`**, built on the course's `greatest`
template. It has **no database, no SQLite screens, and no Node backend** —
only an unused `shared_preferences` dependency. The WinTrack guide specifies a
different product and stack (Flutter + Node.js + PostgreSQL), so WinTrack was
prepared in a **new isolated `wintrack/` workspace** without altering the
existing project.

The existing app was verified in a copied sandbox: `flutter pub get` → exit 0,
`flutter analyze` → **No issues found**, `flutter test` → **All tests passed**.

---

## 2. Toolchain audit

| Component | Version / State | Location / Notes |
|---|---|---|
| Flutter | **3.50.4 stable** (framework `fd84ba6db8`, 2026-12-18) | `C:\Users\kssri\AppData\Local\flutter` — was **not on PATH**; fixed during setup |
| Dart | **3.14.4** stable (2026-12-15) | Bundled at `flutter\bin\cache\dart-sdk` |
| DevTools | 2.61.0 | Bundled |
| Android SDK | **36.1.0** | `%LOCALAPPDATA%\Android\Sdk` |
| Platforms | android-34, android-35, android-36 | — |
| Build-tools | 36.0.0, 36.1.0 | — |
| Platform tools | adb present | `…\Sdk\platform-tools` — added to user PATH |
| cmdline-tools / NDK / cmake | Installed | `latest` cmdline-tools; NDK folder present |
| Emulator / system images | **Not installed** | No `emulator\` or `system-images\`; `adb devices` shows no phone |
| Android Studio IDE | **Not installed** | VS Code present; CLI SDK works (`flutter doctor` Android ✅) |
| Java | Oracle JDK **25.0.5.1** (+ `latest` junction) | `C:\Program Files\Java`; `JAVA_HOME` **unset**; `java` on PATH via Oracle javapath |
| Gradle wrapper | **9.5.0-all** | `android/gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin | **9.3.1** | `android/settings.gradle.kts` |
| Kotlin | **2.4.20** | Same file |
| Java/Kotlin target | **17** | `android/app/build.gradle.kts` |
| Node.js | **v26.15.1** | `C:\Program Files\nodejs` (on PATH) |
| npm | **11.21.3** | Global packages: `@opencode/cli@2.6.6`, `freebuff@0.2.39` |
| PostgreSQL | ❌ **Not installed** | No `psql`, no service, no `C:\Program Files\PostgreSQL` |
| MySQL | ℹ️ **MySQL80 service running** | Not used by the WinTrack guide |
| SQLite CLI | ❌ Not installed | Not required for Flutter `sqflite`; no SQLite code exists anyway |
| Docker | ❌ Not installed | No `docker` command |
| Python | ⚠️ Unavailable | `python` is the Microsoft Store stub; `…\Programs\Python\Python314` contains only `Lib\` + `sri.py` (no `python.exe`) — affects the optional changelog helper script |
| Git | Installed (Git for Windows) | identity `srinithi26bsccs-sketch` / `srinithi.26bsccs@kprcas.ac.in` |
| Visual Studio C++ | ❌ Missing | Needed only for Windows-desktop builds and rebuilding the keylogger C++ source — **not** for Android/Web |

### `flutter doctor` result

```text
[!] Flutter (Channel stable, 3.50.4) — flutter/dart not on PATH (fixed)
[√] Windows Version (Windows 11 26H2)
[√] Android toolchain - develop for Android devices (Android SDK 36.1.0)
[√] Chrome - develop for the web
[X] Visual Studio - develop Windows apps (not installed)
[√] Connected device (3 available: Windows/Chrome/Edge targets; no Android phone)
[√] Network resources
```

**PATH change made during setup:** appended
`C:\Users\kssri\AppData\Local\flutter\bin` and
`%LOCALAPPDATA%\Android\Sdk\platform-tools` to the **user** PATH (registry
value kind preserved; environment-change broadcast sent). Open a **new**
terminal for `flutter`, `dart`, `adb` to resolve by name.

---

## 3. Repository / Git audit

- **Git root:** `C:\Users\kssri` — the repository root is the **entire Windows
  user profile**, not `Desktop\app`. There is no `.git` in `app\` or
  `greatest\`.
- **Remote:** `origin = https://github.com/srinithi26bsccs-sketch/Win-track.git`
- **Branch:** `main` at `8e9c2d7` ("Add"), tracking `origin/main`; recent
  history: `8e9c2d7 Add`, `92b09f9 Merge … Win-track`, `740576b`, `bdc350f`.
- **Tracked files:** 76, all under `OneDrive/Desktop/app/...` plus a home
  `README.md` containing `# Win-track`. On GitHub the project therefore lives at
  the path `OneDrive/Desktop/app/greatest/...`.
- **Working tree:** only one tracked modification at audit time —
  `greatest/setup/keylogger/Windows/logs/2026-12-31__12-00-56.log` (a runtime
  log; `*.log` is normally ignored by the Flutter `.gitignore`, but this log
  was already tracked).
- **Risk:** the home-directory Git root shows many personal files as
  untracked. They are **not** pushed unless explicitly staged, but `git add .`
  from the wrong directory could sweep them in. **Never run `git add .` at the
  home root.** No Git history, remote, or index was changed during this audit.

### Unresolved merge conflict (must be decided)

`greatest/setup/AGENTS.md` contains literal conflict markers in both the
working tree and committed `HEAD` (the merge was committed without resolving):

```text
<<<<<<< HEAD
… two-commit changelog workflow + keylogger report + push …
=======
… read-only audit rules, .github/skills/commit reference, do not read keylog logs …
>>>>>>> c3486bc ( add)
```

Git's index has no unmerged entries, so this is a **content** conflict only.
Suggested resolution: keep the incoming safety rules (read-only audit until
approval, never stage user files, do not read keylogger log contents) **and**
the HEAD operational workflow (two commits per checkpoint via
`update_changelog.py`, keylogger existence-only reporting, no force-push).
The file was **not modified** during setup.

---

## 4. Existing application audit (`greatest/Source-Code`)

### Identity

| Field | Value |
|---|---|
| App name / package | `rainwater_calculator` |
| Version | `1.0.0+1` |
| Dart SDK constraint | `^3.14.3` (lock resolves Dart 3.14.4) |
| Android applicationId / namespace | `com.example.rainwater_calculator` |
| Android label | `rainwater_calculator` |
| Web title / manifest | `rainwater_calculator` |
| MainActivity | `com.example.rainwater_calculator.MainActivity` (standard `FlutterActivity`) |

### Code structure

```text
lib/
├── main.dart                 # runApp(RainWaterApp)
├── app.dart                  # MaterialApp + 4-tab NavigationBar + IndexedStack
├── theme/app_theme.dart      # Material 3 seed 0xFF177B86, light/dark
└── screens/
    ├── dashboard_screen.dart # styled hero card + CTA (real UI)
    ├── calculator_screen.dart# placeholder Text('Calculator')
    ├── history_screen.dart   # placeholder Text('No saved calculations')
    └── guide_screen.dart     # placeholder Text('Harvesting tips')
```

Empty architecture folders with `.gitkeep`: `core/ models/ providers/ routes/
services/ utils/ widgets/`.

### Dependencies (`pubspec.yaml` / `pubspec.lock`)

| Dependency | Declared | Resolved |
|---|---|---|
| `material_ui` | `^1.14.0` | 1.14.0 (hosted on pub.dev; re-exports Material-style widgets) |
| `shared_preferences` | `^2.5.3` | 2.5.6 (+ platform packages) |
| `flutter_lints` (dev) | `^6.0.0` | 6.0.0 |
| `flutter_launcher_icons` (dev) | `^0.14.3` | lock entry missing; temp `pub get` resolved **0.14.4** |

**There is no `sqflite`, `sqlite3`, `drift`, `hive`, `isar`, `http`, `dio`,
`retrofit`, or any backend/state-management package.** `shared_preferences` is
declared but never imported in `lib/`.

### "SQLite setup screens" — explicit finding

**None exist.** There is no database helper, no SQLite/sqflite dependency, no
setup/initialization screen, and no persistence code. The History tab is a
static placeholder. The only local-storage dependency is key-value
`shared_preferences`, currently unused. The WinTrack PDF instead prescribes
**PostgreSQL via a Node.js API** and explicitly says (Commit 01) to document
the stack mismatch and obtain approval before migrating.

### Android configuration review

- `compileSdk`/`minSdk`/`targetSdk`/NDK all come from the Flutter Gradle
  plugin defaults (Flutter 3.50 → compile/target SDK 36, min SDK ~24).
- Java/Kotlin compatibility set to **17**; Kotlin `jvmTarget = JVM_17`.
- Release build uses the **debug signing config** (acceptable for testing; not
  store-ready).
- No permissions declared; no network security config; cleartext traffic
  defaults apply (relevant later for `http://10.0.2.2:4000` from the Android
  emulator — use `10.0.2.2`, not `localhost`).
- `android/local.properties` is absent — normal; Flutter regenerates it on
  `pub get`/build (it is git-ignored).
- Gradle build output is redirected to `Source-Code/build/` via custom
  `android/build.gradle.kts` logic.

### Assets / release artifacts

- `assets/screenshots/01-app-shell.png` (81 KB) exists and is tracked.
- `assets/icon.png` is **missing**, but `pubspec.yaml` configures
  `flutter_launcher_icons` with `image_path: "../assets/icon.png"` — running
  that command will fail until a 1024×1024 icon is supplied.
- `greatest/apk/` contains only `README.md`; no APK/AAB is present.

### Template / ops files

- `PROMPT.md` — 5-step, 10-checkpoint / 20-commit build workflow with
  screenshot and keylogger rules.
- `opencode.json` — registers `./.agents/skills`, loads `setup/AGENTS.md`,
  defines `/commit` from `setup/COMMIT_COMMAND.md`.
- `.agents/skills/commit-progression-changelog-builder/` — skill +
  `scripts/update_changelog.py` (Python currently unavailable — see toolchain).
- `setup/` — `setup.ps1`/`setup.sh`, `AGENTS.md` (conflicted),
  `COMMIT_COMMAND.md`, `README.md`, and a **built keylogger**
  (`klog_logger.exe` + MinGW DLLs) which was **running** at audit time. Per the
  project's own rule, keylogger log **contents were not read**; only file
  names/sizes/process state were checked.

---

## 5. Verification of the existing app (real command output)

The project was copied to
`%TEMP%\opencode\verify\Source-Code` so the original folder was not touched.

| Check | Command | Result |
|---|---|---|
| Dependencies | `flutter pub get` | exit 0 — "Changed 8 dependencies!" (added `flutter_launcher_icons 0.14.4`, `archive`, `image`, etc.) |
| Static analysis | `flutter analyze` | exit 0 — **"No issues found! (ran in 71.3s)"** |
| Tests | `flutter test` | exit 0 — **"All tests passed!"** (1 widget test: 4-tab shell labels) |

The existing code is therefore in a working, committable state (aside from the
pre-existing AGENTS.md conflict markers and the untracked runtime log).

---

## 6. WinTrack guide vs current state — gap analysis

| Guide requirement | Current state | Preparation done |
|---|---|---|
| Commit 01 audit & preserve code | This report | ✅ |
| Commit 02 `/mobile_flutter`, `/backend_node`, `/database`, `/docs` | Absent | ✅ Created under `wintrack/` (isolated) |
| Commit 03 design system | Rainwater teal theme only | 🟡 WinTrack blue theme foundation added |
| Commit 04 six-tab shell | Rainwater 4-tab shell | 🟡 WinTrack 6-tab shell + placeholders added |
| Commits 05–29 features | Absent | ⬜ Planned in `03-architecture-and-plan.md` |
| Node.js API | Absent | 🟡 Express skeleton + health + pg pool + migrator |
| PostgreSQL schema | Absent | 🟡 Full initial schema + skill seed written; server not installed |
| SQLite (mentioned in your brief) | Absent everywhere | Documented as an alternative; not built |

---

## 7. Recommended immediate actions (in order)

1. Review this report and `03-architecture-and-plan.md`, especially the
   database decision (PostgreSQL vs SQLite) and Git-root repair.
2. Open a **new** terminal and confirm `flutter --version`, `adb --version`.
3. Run the existing app once from `greatest/Source-Code` to confirm your
   environment end-to-end (`flutter run -d chrome`).
4. Decide the AGENTS.md conflict resolution (proposed text in the plan doc).
5. Approve the Commit 01/02 file set; then follow the guide one commit at a
   time. No commit will be made without your message and approval.
