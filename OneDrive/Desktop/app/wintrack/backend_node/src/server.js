import { createApp } from './app.js';
import { config } from './config.js';

const app = createApp();

const server = app.listen(config.port, () => {
  console.log(
    `WinTrack API v0.1.0 listening on http://localhost:${config.port} (${config.nodeEnv})`,
  );
  console.log(
    `Database: ${config.databaseUrl ? 'DATABASE_URL configured' : 'DATABASE_URL not set (health route still works)'}`,
  );
});

function shutdown(signal) {
  console.log(`\n${signal} received — closing HTTP server...`);
  server.close(() => process.exit(0));
  setTimeout(() => process.exit(1), 10_000).unref();
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));
