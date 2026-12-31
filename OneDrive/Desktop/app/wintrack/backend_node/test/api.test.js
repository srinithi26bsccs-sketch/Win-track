import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';

import { createApp } from '../src/app.js';
import { closeDb, getDb } from '../src/db/sqlite.js';

let server;
let baseUrl;

before(async () => {
  closeDb();
  getDb(':memory:');
  const app = createApp();
  await new Promise((resolve) => {
    server = app.listen(0, '127.0.0.1', () => {
      const addr = server.address();
      baseUrl = `http://127.0.0.1:${addr.port}`;
      resolve();
    });
  });
});

after(async () => {
  if (server) {
    await new Promise((resolve) => server.close(resolve));
  }
  closeDb();
});

test('health and SQLite db readiness respond ok', async () => {
  const healthRes = await fetch(`${baseUrl}/api/health`);
  assert.equal(healthRes.status, 200);
  const health = await healthRes.json();
  assert.equal(health.status, 'ok');
  assert.equal(health.database, 'sqlite');

  const dbRes = await fetch(`${baseUrl}/api/health/db`);
  assert.equal(dbRes.status, 200);
  const dbBody = await dbRes.json();
  assert.equal(dbBody.result.ok, 1);

  const notFoundRes = await fetch(`${baseUrl}/api/does-not-exist`);
  assert.equal(notFoundRes.status, 404);
  const notFoundBody = await notFoundRes.json();
  assert.equal(notFoundBody.error.code, 'NOT_FOUND');

  const badJsonRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: '{bad-json',
  });
  assert.equal(badJsonRes.status, 400);
  const badJsonBody = await badJsonRes.json();
  assert.equal(badJsonBody.error.code, 'INVALID_JSON');
});

test('auth register, login, me, and achievement CRUD flow with SQLite', async () => {
  // Unauthenticated access is rejected
  const unauthRes = await fetch(`${baseUrl}/api/achievements`);
  assert.equal(unauthRes.status, 401);

  // Validation rejects short password
  const badRegRes = await fetch(`${baseUrl}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      name: 'Test User',
      email: 'test@example.com',
      password: '123',
    }),
  });
  assert.equal(badRegRes.status, 400);

  // Validation rejects password confirmation mismatch
  const mismatchRes = await fetch(`${baseUrl}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      confirmPassword: 'different123',
    }),
  });
  assert.equal(mismatchRes.status, 400);

  // Register valid user
  const regRes = await fetch(`${baseUrl}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      confirmPassword: 'password123',
    }),
  });
  assert.equal(regRes.status, 201);
  const regBody = await regRes.json();
  assert.ok(regBody.token);
  assert.equal(regBody.user.email, 'test@example.com');
  assert.equal(regBody.user.emailVerified, false);
  assert.ok(regBody.devVerificationCode);

  // Unique email enforcement (case-insensitive)
  const dupRes = await fetch(`${baseUrl}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      name: 'Duplicate User',
      email: 'TEST@example.com',
      password: 'password123',
      confirmPassword: 'password123',
    }),
  });
  assert.equal(dupRes.status, 409);

  // Invalid verification code fails
  const badVerifyRes = await fetch(`${baseUrl}/api/auth/verify-email`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      code: '000000',
    }),
  });
  assert.equal(badVerifyRes.status, 400);

  // Valid verification code marks emailVerified = true
  const verifyRes = await fetch(`${baseUrl}/api/auth/verify-email`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      code: regBody.devVerificationCode,
    }),
  });
  assert.equal(verifyRes.status, 200);
  const verifyBody = await verifyRes.json();
  assert.equal(verifyBody.verified, true);
  assert.equal(verifyBody.user.emailVerified, true);

  // Login
  const loginRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      password: 'password123',
    }),
  });
  assert.equal(loginRes.status, 200);
  const { token } = await loginRes.json();

  // /api/auth/me
  const meRes = await fetch(`${baseUrl}/api/auth/me`, {
    headers: { authorization: `Bearer ${token}` },
  });
  assert.equal(meRes.status, 200);
  const meBody = await meRes.json();
  assert.equal(meBody.user.email, 'test@example.com');

  // Create achievement
  const createRes = await fetch(`${baseUrl}/api/achievements`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({
      title: 'Shipped WinTrack API',
      description: 'Built modular Express + SQLite backend.',
      achievedOn: '2026-12-31',
      category: 'technical',
      organization: 'WinTrack',
      skills: ['Programming', 'System Design'],
      outcomes: 'Organized routes, controllers, validation, auth, SQLite.',
      evidenceReferences: ['ev-architecture-doc.pdf'],
    }),
  });
  assert.equal(createRes.status, 201);
  const { item } = await createRes.json();
  assert.equal(item.title, 'Shipped WinTrack API');
  assert.deepEqual(item.skills, ['Programming', 'System Design']);
  assert.deepEqual(item.evidenceReferences, ['ev-architecture-doc.pdf']);
  assert.ok(item.ownerId);
  assert.ok(item.createdAt);
  assert.ok(item.updatedAt);

  // Retrieve single achievement by ID
  const getOneRes = await fetch(`${baseUrl}/api/achievements/${item.id}`, {
    headers: { authorization: `Bearer ${token}` },
  });
  assert.equal(getOneRes.status, 200);
  const { item: retrieved } = await getOneRes.json();
  assert.equal(retrieved.id, item.id);
  assert.deepEqual(retrieved.skills, ['Programming', 'System Design']);

  // List achievements
  const listRes = await fetch(`${baseUrl}/api/achievements`, {
    headers: { authorization: `Bearer ${token}` },
  });
  assert.equal(listRes.status, 200);
  const listBody = await listRes.json();
  assert.equal(listBody.items.length, 1);

  // Update achievement
  const patchRes = await fetch(`${baseUrl}/api/achievements/${item.id}`, {
    method: 'PATCH',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ title: 'Shipped WinTrack API v1' }),
  });
  assert.equal(patchRes.status, 200);
  const patchBody = await patchRes.json();
  assert.equal(patchBody.item.title, 'Shipped WinTrack API v1');

  // Delete achievement
  const delRes = await fetch(`${baseUrl}/api/achievements/${item.id}`, {
    method: 'DELETE',
    headers: { authorization: `Bearer ${token}` },
  });
  assert.equal(delRes.status, 204);
});

test('bot protection, safe login errors, session refresh, logout, and forgot-password', async () => {
  // Bot honeypot trap rejects automated submissions
  const botRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      password: 'password123',
      website: 'https://spam.example.com',
    }),
  });
  assert.equal(botRes.status, 400);

  // Wrong password returns generic safe error
  const badLoginRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      password: 'wrong-password',
    }),
  });
  assert.equal(badLoginRes.status, 401);
  const badLoginBody = await badLoginRes.json();
  assert.equal(badLoginBody.error.message, 'Invalid email or password.');

  // Valid login returns access token + refreshToken
  const loginRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      password: 'password123',
    }),
  });
  assert.equal(loginRes.status, 200);
  const loginBody = await loginRes.json();
  assert.ok(loginBody.token);
  assert.ok(loginBody.refreshToken);

  // Refresh rotates token
  const refreshRes = await fetch(`${baseUrl}/api/auth/refresh`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ refreshToken: loginBody.refreshToken }),
  });
  assert.equal(refreshRes.status, 200);
  const refreshBody = await refreshRes.json();
  assert.ok(refreshBody.refreshToken);
  assert.notEqual(refreshBody.refreshToken, loginBody.refreshToken);

  // Logout revokes the new refresh token
  const logoutRes = await fetch(`${baseUrl}/api/auth/logout`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ refreshToken: refreshBody.refreshToken }),
  });
  assert.equal(logoutRes.status, 200);

  // Reusing revoked refresh token is rejected
  const reusedRes = await fetch(`${baseUrl}/api/auth/refresh`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ refreshToken: refreshBody.refreshToken }),
  });
  assert.equal(reusedRes.status, 401);

  // Forgot-password always returns generic safe confirmation
  const forgotRes = await fetch(`${baseUrl}/api/auth/forgot-password`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ email: 'nobody@example.com' }),
  });
  assert.equal(forgotRes.status, 200);
  const forgotBody = await forgotRes.json();
  assert.equal(forgotBody.sent, true);
});

test('profiles require auth and enforce per-user data isolation', async () => {
  // Unauthenticated access blocked
  const unauthRes = await fetch(`${baseUrl}/api/profiles/me`);
  assert.equal(unauthRes.status, 401);

  // User A logs in and updates profile + creates an achievement
  const loginA = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      password: 'password123',
    }),
  });
  const { token: tokenA } = await loginA.json();

  const updateRes = await fetch(`${baseUrl}/api/profiles/me`, {
    method: 'PUT',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${tokenA}`,
    },
    body: JSON.stringify({
      roleType: 'professional',
      headline: 'Senior Flutter Engineer',
      organization: 'WinTrack Labs',
      departmentOrRole: 'Mobile Platform',
      location: 'Bengaluru',
      graduationOrExperience: '5 years',
    }),
  });
  assert.equal(updateRes.status, 200);
  const { profile: profileA } = await updateRes.json();
  assert.equal(profileA.roleType, 'professional');
  assert.equal(profileA.organization, 'WinTrack Labs');

  const achRes = await fetch(`${baseUrl}/api/achievements`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${tokenA}`,
    },
    body: JSON.stringify({
      title: 'Private User A Win',
      achievedOn: '2026-12-31',
      category: 'work',
    }),
  });
  const { item: achA } = await achRes.json();

  // User B registers — gets their own empty profile and cannot access User A's achievement
  const regB = await fetch(`${baseUrl}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      name: 'User B',
      email: 'userb@example.com',
      password: 'Password2',
      confirmPassword: 'Password2',
    }),
  });
  const { token: tokenB } = await regB.json();

  const profileBRes = await fetch(`${baseUrl}/api/profiles/me`, {
    headers: { authorization: `Bearer ${tokenB}` },
  });
  assert.equal(profileBRes.status, 200);
  const { profile: profileB } = await profileBRes.json();
  assert.equal(profileB.organization, '');

  const crossRead = await fetch(`${baseUrl}/api/achievements/${achA.id}`, {
    headers: { authorization: `Bearer ${tokenB}` },
  });
  assert.equal(crossRead.status, 404);
});

test('skills API lists built-in skills, supports custom tags, and prevents duplicates', async () => {
  const loginRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      email: 'test@example.com',
      password: 'password123',
    }),
  });
  const { token } = await loginRes.json();

  // List built-in skills + categories
  const listRes = await fetch(`${baseUrl}/api/skills`, {
    headers: { authorization: `Bearer ${token}` },
  });
  assert.equal(listRes.status, 200);
  const listBody = await listRes.json();
  assert.equal(listBody.skills.length, 12);
  assert.ok(listBody.categories.includes('technical'));
  assert.ok(listBody.skills.some((s) => s.name === 'Programming' && s.isBuiltIn));

  // Rejects case-insensitive duplicate of built-in skill
  const dupBuiltInRes = await fetch(`${baseUrl}/api/skills`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ name: 'programming' }),
  });
  assert.equal(dupBuiltInRes.status, 409);

  // Create custom skill
  const createRes = await fetch(`${baseUrl}/api/skills`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ name: 'Flutter' }),
  });
  assert.equal(createRes.status, 201);
  const { skill } = await createRes.json();
  assert.equal(skill.name, 'Flutter');
  assert.equal(skill.isBuiltIn, false);

  // Rejects case-insensitive duplicate of custom skill
  const dupCustomRes = await fetch(`${baseUrl}/api/skills`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ name: 'flutter' }),
  });
  assert.equal(dupCustomRes.status, 409);

  // Delete custom skill
  const delRes = await fetch(`${baseUrl}/api/skills/${skill.id}`, {
    method: 'DELETE',
    headers: { authorization: `Bearer ${token}` },
  });
  assert.equal(delRes.status, 204);
});
