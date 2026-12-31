# WinTrack Database (`database/`)

PostgreSQL schema migrations and seed data. The Flutter app **never** connects
here directly — only the Node.js API accesses this database.

> Status: initial schema (`001_init.sql`) and skill seed (`002_seed_skills.sql`)
> are ready. PostgreSQL is **not yet installed** on this machine; the API and
> Flutter shell run without it.

## Files

```text
database/
├── README.md
└── migrations/
    ├── 001_init.sql          # users, profiles, achievements, evidence,
    │                         # skills, reports, highlights, settings, sharing
    └── 002_seed_skills.sql   # 12 built-in skills (idempotent)
```

## One-time PostgreSQL setup (Windows)

Option A — installer (recommended for this PC):

1. Download PostgreSQL 16/17 for Windows from
   <https://www.postgresql.org/download/windows/> and install with the
   **Command Line Tools** component; remember the `postgres` password.
2. Add `C:\Program Files\PostgreSQL\17\bin` to PATH (or use full paths).
3. Create the database and a least-privilege login role:

```powershell
# using psql (enter the postgres password when prompted)
psql -U postgres -c "CREATE ROLE wintrack WITH LOGIN PASSWORD 'wintrack';"
psql -U postgres -c "CREATE DATABASE wintrack OWNER wintrack;"
```

Option B — portable binaries: download the zip from EnterpriseDB, `initdb`,
`pg_ctl start`, then run the same two `psql` commands.

> Docker is **not** installed on this machine, so a `docker-compose.yml` is not
> provided yet. If Docker Desktop is installed later, a compose file can be
> added.

## Configure the API and run migrations

```powershell
cd C:\Users\kssri\OneDrive\Desktop\app\wintrack\backend_node
copy .env.example .env
# edit .env so DATABASE_URL matches your role/password, e.g.
# DATABASE_URL=postgresql://wintrack:wintrack@localhost:5432/wintrack
npm install
npm run migrate
```

Expected output:

```text
applied 001_init.sql
applied 002_seed_skills.sql
All migrations applied.
```

Verify:

```powershell
psql -U wintrack -d wintrack -c "\dt"
# or open http://localhost:4000/api/health/db after starting the API
```

## Schema overview

| Table | Purpose | Guide commit |
|---|---|---|
| `users` | Auth identity + unique email | 06–07 |
| `profiles` | Career context (student/professional) | 08 |
| `skills` / `achievement_skills` | Skill library + tagging | 15 |
| `achievements` | Core records, categories, metrics, archive | 09–12, 16–17 |
| `evidence` | File metadata + review status (no blobs) | 13–14, 23 |
| `reports` / `report_achievements` | Quarterly & resume reports | 18–21 |
| `resume_highlights` | Editable resume bullets | 20 |
| `user_settings` | Theme, notifications, privacy JSON | 26 |
| `sharing_links` | Revocable opt-in sharing tokens | 24 |

Design rules applied: foreign keys with `ON DELETE` behavior, owner-scoped
indexes, `CHECK` constraints, `updated_at` triggers, JSONB for flexible
preferences/metrics, and parameterized access from Node.
