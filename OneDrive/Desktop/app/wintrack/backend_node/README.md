# WinTrack API (`backend_node`)

Node.js + Express REST API for WinTrack. The Flutter client calls this API; it
never connects directly to PostgreSQL (guide security boundary).

> Status: **Commit 02 skeleton** — app boots, CORS + JSON parsing + centralized
> errors + health checks are wired. Auth, achievements, evidence, skills,
> reports and settings routes arrive in Commits 06–26.

## Requirements

- Node.js 20+ (this machine has **v26.15.1** / npm 11.21.3)
- PostgreSQL 14+ (**not installed yet** — see `../database/README.md`)

## Run

```powershell
cd C:\Users\kssri\OneDrive\Desktop\app\wintrack\backend_node
npm install
copy .env.example .env       # then edit DATABASE_URL if PostgreSQL is ready
npm run dev                 # or: npm start
```

- API root: http://localhost:4000/
- Liveness: http://localhost:4000/api/health
- Database readiness: http://localhost:4000/api/health/db (needs PostgreSQL + migrations)

The server starts even without a database; only database-backed routes return
`503 DB_NOT_CONFIGURED`.

## Scripts

| Command | Purpose |
|---|---|
| `npm run dev` | Start with `node --watch` auto-restart |
| `npm start` | Start once |
| `npm run migrate` | Apply SQL files from `../database/migrations` in order |

## Layout

```text
src/
├── server.js              # HTTP bootstrap + graceful shutdown
├── app.js                 # Express app (middleware + router registration)
├── config.js              # Environment configuration
├── db/pool.js             # Shared pg Pool + query helper
├── db/migrate.js          # SQL migration runner
├── middleware/errorHandler.js
└── routes/health.routes.js
```

## Conventions for later commits

- Validate every request body/query (e.g. `zod` or `express-validator`).
- Use parameterized queries (`$1, $2`) — never string-concatenate SQL.
- Every achievement/evidence/report query is owner-scoped with the
  authenticated user id.
- Secrets only in `.env` (git-ignored), never committed.
