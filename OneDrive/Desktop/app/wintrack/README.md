# WinTrack Workspace

Career achievement log for students and working professionals — record
accomplishments with evidence, tag skills, and generate quarterly appraisal
summaries and resume highlights.

Target stack (per `WinTrack_Flutter_NodeJS_PostgreSQL_Development_Guide.pdf`):
**Flutter · Node.js/Express · PostgreSQL**.

---

## Workspace layout

All WinTrack development lives inside this `wintrack/` folder (any unrelated pre-existing files in `../greatest/` are left untouched).

```text
wintrack/
├── mobile_flutter/       # Flutter client — 6-tab shell (guide Commits 03–04 foundation)
├── backend_node/         # Node.js + Express API skeleton (guide Commit 02)
├── database/             # PostgreSQL migrations + seed (schema for Commits 06–26)
└── docs/                 # Audit, setup/run, architecture & 29-commit plan
```

The guide's suggested layout is `/mobile_flutter`, `/backend_node`, `/database`,
`/docs` at repository root. They are nested under `wintrack/` here and can be
promoted to the repository root later if the Git layout is repaired (see
`docs/03-architecture-and-plan.md`).

---

## Quick start

### 1. WinTrack Flutter client

```powershell
cd C:\Users\kssri\OneDrive\Desktop\app\wintrack\mobile_flutter
flutter pub get
flutter run -d chrome --web-port=8090
```

### 2. WinTrack API

```powershell
cd C:\Users\kssri\OneDrive\Desktop\app\wintrack\backend_node
npm install
copy .env.example .env
npm run dev          # http://localhost:4000/api/health
```

### 3. Database (optional for the first run)

PostgreSQL is not installed yet. The API and app run without it; database-backed
features need it. Follow [`database/README.md`](database/README.md), then:

```powershell
npm run migrate      # from backend_node/
```

Full details: [`docs/02-setup-and-run.md`](docs/02-setup-and-run.md).

---

## Current status (2026-12-31)

| Area | State |
|---|---|
| Environment audit | ✅ Complete — [`docs/01-audit-report.md`](docs/01-audit-report.md) |
| Flutter PATH | ✅ Added `…\flutter\bin` and Android `platform-tools` to **user** PATH (new terminals) |
| WinTrack Flutter shell | ✅ Created; 6-tab navigation + theme + placeholder screens + smoke tests |
| Node API skeleton | ✅ Express app, health routes, error handling, pg pool, migration runner |
| Database schema | ✅ Initial migration + skill seed written; ⏳ PostgreSQL install pending |
| Feature commits 05–29 | ⬜ Not started — see [`docs/03-architecture-and-plan.md`](docs/03-architecture-and-plan.md) |
| Git commits | ⛔ None made — per project workflow, commits need your review and message |

## Important open decisions

1. **Database:** the PDF mandates **PostgreSQL**; your brief mentioned **SQLite**.
   Nothing is final — see the decision record in
   [`docs/03-architecture-and-plan.md`](docs/03-architecture-and-plan.md#decision-record).
2. **Git root:** the repository root is currently `C:\Users\kssri` (your whole
   user profile), so project paths on GitHub start with
   `OneDrive/Desktop/app/...`. Repair plan is documented; not changed.
