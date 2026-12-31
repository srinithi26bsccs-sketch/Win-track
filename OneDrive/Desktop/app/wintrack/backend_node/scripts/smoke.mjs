/**
 * Boots the API on the default port, checks / and /api/health, then stops it.
 * Usage: node scripts/smoke.mjs   (from backend_node/)
 */
import { spawn } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');

const child = spawn(process.execPath, ['src/server.js'], {
  cwd: root,
  stdio: ['ignore', 'pipe', 'pipe'],
  env: process.env,
});

let logs = '';
child.stdout.on('data', (d) => (logs += d.toString()));
child.stderr.on('data', (d) => (logs += d.toString()));

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

try {
  await sleep(1800);

  const rootRes = await fetch('http://127.0.0.1:4000/');
  const rootBody = await rootRes.json();
  console.log('GET /            ->', rootRes.status, rootBody.name);

  const healthRes = await fetch('http://127.0.0.1:4000/api/health');
  const health = await healthRes.json();
  console.log('GET /api/health  ->', healthRes.status, JSON.stringify(health));

  if (healthRes.status !== 200 || health.status !== 'ok') {
    throw new Error('Health check did not return ok');
  }

  const dbRes = await fetch('http://127.0.0.1:4000/api/health/db');
  const dbText = await dbRes.text();
  console.log('GET /api/health/db ->', dbRes.status, dbText.slice(0, 180));

  console.log('\nSMOKE TEST PASSED');
} catch (error) {
  console.error('\nSMOKE TEST FAILED:', error.message);
  console.error('--- server logs ---\n' + logs);
  process.exitCode = 1;
} finally {
  child.kill();
}
