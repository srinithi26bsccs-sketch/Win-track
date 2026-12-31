# 03 — Architecture, Decisions & 29-Commit Plan

This document maps the WinTrack PDF guide onto this machine's reality and
records the decisions made while preparing the workspace.

---

## 1. Target architecture (from the guide)

```text
┌──────────────────────┐        HTTPS/JSON         ┌──────────────────────┐
│  Flutter client      │  ───────────────────────▶ │  Node.js API         │
│  mobile_flutter/     │   /api/auth, /achievements │  backend_node/       │
│  (Android, Web)      │   /evidence, /skills ...   │  Express + pg        │
└──────────────────────┘                            └──────────┬───────────┘
        │                                                        │ SQL (parameterized)
        │  Never connects directly to PostgreSQL                 ▼
        │                                             ┌──────────────────────┐
        └────────────────────────────────────────────▶ │  PostgreSQL         │
                                                       │  database/          │
                                                       │  migrations + seed  │
                                                       └──────────────────────┘
                                                              │
                                              Evidence files │ (Commit 13)
                                                              ▼
                                              Secure file/object storage
                                              (metadata only in PostgreSQL)
```

Security boundaries (guide checklist):

- Flutter calls the API only; no DB credentials in the app.
- Node authenticates every protected request and enforces **owner-scoped**
  queries (`WHERE owner_id = $authUserId`).
- All SQL is parameterized; passwords hashed (Commit 06, e.g. `bcrypt`/`argon2`).
- Secrets live in `.env` (git-ignored), never in Git.
- Evidence binaries go to configured storage; PostgreSQL stores metadata.

---

## 2. Workspace layout (Commit 02, adapted)

The guide suggests `/mobile_flutter`, `/backend_node`, `/database`, `/docs` at
repo root. Because the existing project must be preserved and the Git root is
the home directory, the same four modules were created under `wintrack/`:

```text
wintrack/
├── README.md
├── mobile_flutter/                 # Flutter app (package name: wintrack)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart                # 6-tab shell + IndexedStack
│   │   ├── theme/app_theme.dart    # WinTrack blue M3 theme
│   │   ├── screens/                # dashboard + 5 feature placeholders
│   │   ├── widgets/                # ComingSoonView
│   │   ├── core/ models/ providers/ routes/ services/ utils/   # .gitkeep
│   │   └── (test/widget_test.dart)
│   └── android, web, ...           # flutter create output (android,web)
├── backend_node/
│   ├── package.json                # express, cors, dotenv, pg
│   ├── .env.example
│   ├── scripts/smoke.mjs
│   └── src/
│       ├── server.js  app.js  config.js
│       ├── db/pool.js  db/migrate.js
│       ├── middleware/errorHandler.js
│       └── routes/health.routes.js
├── database/
│   ├── README.md
│   └── migrations/001_init.sql, 002_seed_skills.sql
└── docs/
    ├── 01-audit-report.md
    ├── 02-setup-and-run.md
    └── 03-architecture-and-plan.md
```

When the Git layout is repaired (see ADR-004), these four folders can be
promoted to the repository root without changing their contents.

---

## 3. Data model summary

`001_init.sql` creates:

- **users** — auth identity; case-insensitive unique email index; password hash.
- **profiles** — 1:1 career context (student/professional, institution/org).
- **skills** + **achievement_skills** — skill library and M:N tagging.
- **achievements** — core record: title, description, date, category (9 allowed
  values), organization, outcomes, `metrics JSONB`, active/archived status.
- **evidence** — file metadata + review status (`not_reviewed`, `reviewed`,
  `needs_attention`); no file blobs.
- **reports** + **report_achievements** — quarterly appraisal / resume report
  headers with period and JSON content, plus source-record links.
- **resume_highlights** — editable, reorderable bullets.
- **user_settings** — theme/notifications/privacy JSONB.
- **sharing_links** — revocable, expiring opt-in share tokens.

All owner-owned tables carry `owner_id` foreign keys with `ON DELETE CASCADE`,
indexes for the expected list/filter/date queries, `CHECK` constraints, and
`updated_at` triggers.

---

## 4. API endpoint plan (later commits)

| Router | Endpoints (planned) | Commit |
|---|---|---|
| `/api/auth` | `POST /register`, `POST /login`, `POST /logout`, `GET /me`, `POST /refresh` | 06–07 |
| `/api/profiles` | `GET /me`, `PUT /me` | 08 |
| `/api/achievements` | CRUD + `POST /:id/archive`, list with category/skill/org/date filters + search | 09–12, 16–17 |
| `/api/evidence` | upload (multipart, type/size validation), list vault, `GET /:id/download`, `DELETE`, `PATCH /:id/review` | 13–14, 23 |
| `/api/skills` | list built-in + custom, create, tag/untag achievement | 15 |
| `/api/reports` | quarter preview, appraisal draft, resume bullets, save, PDF export metadata | 18–21 |
| `/api/analytics` | category/skill/quarter aggregates | 22 |
| `/api/sharing` | create/revoke share links | 24 |
| `/api/reminders` | notification preferences + provider integration point | 25 |
| `/api/settings` | get/update settings, change password, delete account | 26 |

Cross-cutting: `express-validator` or `zod` validation, JWT auth middleware,
owner-scope middleware, centralized errors (already wired), request logging,
and a test database for API tests in Commit 28.

### Flutter state management (proposed)

The current shell uses a simple `StatefulWidget` + `IndexedStack` pattern.
Before Commit 06 (auth), introduce a lightweight, testable structure
consistent with the `providers/` and `services/` folders:

- `services/api_client.dart` — `http`/`dio` wrapper with base URL, token
  injection, error mapping.
- `services/auth_service.dart`, `achievement_service.dart`, …
- `providers/` — `ChangeNotifier` controllers (or Riverpod if preferred).
- `models/` — from/to JSON for each entity.
- `routes/` — named routes + auth guard.
- Token storage via `flutter_secure_storage` (not plain SharedPreferences).

This is a proposal to confirm at Commit 05/06; the skeleton deliberately adds
no state package yet.

---

## 5. Decision record

### ADR-001 — Database choice: PostgreSQL prepared; SQLite still open

- **Guide requirement:** PostgreSQL + Node API; Flutter never touches the DB.
- **Your brief mentioned:** "sqlite setup screens".
- **Machine reality:** no PostgreSQL and no Docker; MySQL80 is running; no
  SQLite code exists in the project.
- **What was prepared:** the guide-faithful PostgreSQL schema + Node `pg`
  data layer, which runs without a live DB for now.
- **Options before Commit 06/09:**
  1. **PostgreSQL (recommended for guide fidelity)** — install PostgreSQL for
     Windows (or Docker later), run migrations. No app code changes.
  2. **Node + SQLite** — swap `pg` for `better-sqlite3` and adapt the migration
     SQL (JSONB/UUID/`timestamptz` need small changes); zero DB server install;
     still a real backend.
  3. **Flutter-only SQLite (`sqflite`)** — offline-first, no Node API; this
     deviates from the PDF's architecture and would not satisfy the Node/
     PostgreSQL checklist, but matches "SQLite setup screens" most directly.
  4. **Node + existing MySQL** — replace `pg` with `mysql2` and adapt DDL.
- **Status:** ⏳ **Awaiting your choice.** Nothing about the schema is
  irreversible; migrations are plain SQL files.

### ADR-002 — Location: isolated `wintrack/` folder

All new work is under `app/wintrack/` so `greatest/` stays byte-for-byte
preserved. If the assignment expects the modules at the repository root, they
can be moved after the Git decision (ADR-004).

### ADR-003 — UI import convention: `material_ui`

This SDK's `flutter/material.dart` is deprecated in favor of the hosted
`material_ui` package. WinTrack code imports `package:material_ui/material_ui.dart` so
`flutter analyze` stays at zero issues.

### ADR-004 — Git repository root is the user profile

The `.git` directory is `C:\Users\kssri\.git`, so tracked paths include
`OneDrive/Desktop/app/...`. Options:

1. **Leave as-is (safe default):** commit only explicit paths, never
   `git add .`; keep the two-commit changelog workflow from the project.
2. **Clean nested repository:** create a fresh Git repo in `app/` (or
   `app/wintrack/`) with a proper `.gitignore`, then add the Win-track remote
   (and the classroom remote from the PDF if needed). Old history stays in the
   home repo but the assignment repo becomes clean.
3. **Rewrite history with `git filter-repo`** to strip the
   `OneDrive/Desktop/app/` prefix — destructive; only with a backup and your
   explicit approval.

No Git operations beyond read-only status/log were performed.

### ADR-005 — AGENTS.md conflict markers

`greatest/setup/AGENTS.md` is committed with unresolved conflict markers.
Proposed merged policy:

- Audit is read-only until the user approves writes; never stage user files.
- Commits follow the two-commit progression workflow (change +
  `docs(changelog): …`) and push only after approval.
- Keylogger: report existence/status only; never read log contents.
- Never force-push; never commit secrets or `android/local.properties`.

Applying this edit is pending your approval because it modifies a preserved
file.

---

## 6. 29-commit checklist

Status legend: ✅ prepared in working tree (not committed) · 🟡 partial · ⬜ not started.

| # | Guide commit | Status | Notes / next action |
|---|---|---|---|
| 01 | Project initialization & template audit | ✅ | `docs/01-audit-report.md`; existing app verified |
| 02 | Architecture & folder organization | ✅ | Four modules + skeleton; this doc |
| 03 | Brand identity & design system | 🟡 | WinTrack blue M3 theme + typography defaults; full tokens/spacing still to refine |
| 04 | Responsive shell & navigation | 🟡 | 6-tab `NavigationBar` + placeholders; tablet/rail layout not yet adaptive |
| 05 | Public landing / onboarding | ⬜ | Responsive landing with sign-in/register entry |
| 06 | Registration + password hashing | ⬜ | Needs ADR-001 DB choice; `/api/auth/register` |
| 07 | Login, logout, protected routes | ⬜ | JWT + secure storage + auth guard |
| 08 | Profile & career context | ⬜ | `profiles` table ready |
| 09 | Achievement data model | ✅ schema / ⬜ API+UI | `achievements` table + indexes ready |
| 10 | Dashboard overview | 🟡 UI shell / ⬜ live data | Static zero-state cards now; wire API after auth |
| 11 | Create achievement workflow | ⬜ | Form + validated endpoint |
| 12 | View/edit/delete/archive | ⬜ | Owner-scoped endpoints; archive column ready |
| 13 | Evidence upload & validation | ⬜ | Storage decision needed; `evidence` table ready |
| 14 | Evidence Vault & preview | ⬜ | Vault tab placeholder exists |
| 15 | Skill library & tagging | ✅ seed / ⬜ API+UI | 12 built-in skills seeded |
| 16 | Categories & combinable filters | ⬜ | Category CHECK + indexes ready |
| 17 | Search & timeline | ⬜ | — |
| 18 | Quarterly reporting & date selection | ⬜ | Quarter columns + report tables ready |
| 19 | Appraisal summary generator | ⬜ | Must use saved facts only |
| 20 | Resume highlights generator | ⬜ | `resume_highlights` table ready |
| 21 | Report preview & PDF export | ⬜ | — |
| 22 | Analytics & charts | ⬜ | Aggregate queries |
| 23 | Evidence review workflow | ✅ statuses / ⬜ UI | `evidence.status` + notes ready |
| 24 | Privacy, sharing, ownership | ✅ table / ⬜ API+UI | `sharing_links` ready |
| 25 | Notifications & reminders | ⬜ | Document provider integration point |
| 26 | Settings & account controls | ✅ table / ⬜ UI+API | `user_settings` JSONB ready |
| 27 | Accessibility & responsive polish | ⬜ | Semantics labels, contrast, states |
| 28 | E2E tests & security review | 🟡 | Shell widget tests + API smoke script started |
| 29 | Integration, docs, deployment | 🟡 docs started | Final README + env/deploy docs later |

---

## 7. Suggested next checkpoint

After you confirm the database choice (ADR-001) and Git handling (ADR-004), the
next implementation checkpoint should be **Commits 03–05**: finish the design
tokens, make the shell adaptive (navigation rail on wide screens), and build
the landing/onboarding screen — all before auth. Each checkpoint will:

1. show changed files and real `flutter analyze` / `flutter test` / Node output,
2. ask for a commit message,
3. only then stage the explicit paths and follow the repository's
   changelog workflow.
