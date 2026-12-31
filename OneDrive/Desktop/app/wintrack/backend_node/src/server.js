import { createApp } from './app.js';
import { config } from './config.js';
import { closeDb, getDb } from './db/sqlite.js';

getDb();
const app = createApp();

const server = app.listen(config.port, () => {
  console.log(
    `WinTrack API v0.1.0 listening on http://localhost:${config.port} (${config.nodeEnv})`,
  );
  console.log(`SQLite database: ${config.sqlitePath}`);
});

function shutdown(signal) {
  console.log(`\n${signal} received — closing HTTP server...`);
  server.close(() => {
    closeDb();
    process.exit(0);
  });
  setTimeout(() => process.exit(1), 10_000).unref();
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));
