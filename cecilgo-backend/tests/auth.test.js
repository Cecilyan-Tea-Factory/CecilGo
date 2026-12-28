const { describe, it, before, after } = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const {
  normalizeSriLankaMobile,
  isValidUserId,
  normalizeUserId,
  isValidPassword,
  isLikelyMobileIdentifier,
} = require('../src/utils/validators');
const {
  hashToken,
  generateAccessToken,
  verifyAccessToken,
  generateRefreshToken,
  verifyRefreshToken,
  generateNumericOtp,
  safeEqualHex,
} = require('../src/utils/tokens');
const app = require('../src/app');

describe('CecilGo Validators', () => {
  it('normalizes Sri Lanka mobile numbers to +94 XXXXXXXXX', () => {
    assert.equal(normalizeSriLankaMobile('0771234567'), '+94 771234567');
    assert.equal(normalizeSriLankaMobile('771234567'), '+94 771234567');
    assert.equal(normalizeSriLankaMobile('+94 77 123 4567'), '+94 771234567');
    assert.equal(normalizeSriLankaMobile('94771234567'), '+94 771234567');
    assert.equal(normalizeSriLankaMobile('12345'), null);
    assert.equal(normalizeSriLankaMobile(''), null);
  });

  it('validates User IDs with letters and numbers', () => {
    assert.equal(isValidUserId('MGR012'), true);
    assert.equal(isValidUserId('MGR-40'), true);
    assert.equal(normalizeUserId(' mgr-40 '), 'MGR-40');
    assert.equal(isValidUserId('MANAGER'), false);
    assert.equal(isValidUserId('123456'), false);
    assert.equal(isValidUserId('MGR 40'), false);
  });

  it('enforces password policy (8+ chars and >=1 special char)', () => {
    assert.equal(isValidPassword('CecilGo@1'), true);
    assert.equal(isValidPassword('short@1'), false);
    assert.equal(isValidPassword('NoSpecial123'), false);
  });

  it('detects mobile vs User ID login identifiers', () => {
    assert.equal(isLikelyMobileIdentifier('+94 771234567'), true);
    assert.equal(isLikelyMobileIdentifier('0771234567'), true);
    assert.equal(isLikelyMobileIdentifier('MGR-40'), false);
  });
});

describe('CecilGo Tokens & OTP Helpers', () => {
  it('signs and verifies access & refresh tokens', () => {
    const fakeUser = {
      _id: '507f1f77bcf86cd799439011',
      userId: 'MGR-40',
      role: 'manager',
    };

    const access = generateAccessToken(fakeUser);
    const decodedAccess = verifyAccessToken(access);
    assert.equal(decodedAccess.sub, fakeUser._id);
    assert.equal(decodedAccess.userId, 'MGR-40');
    assert.equal(decodedAccess.role, 'manager');

    const { token: refresh, expiresAt } = generateRefreshToken(fakeUser, true);
    const decodedRefresh = verifyRefreshToken(refresh);
    assert.equal(decodedRefresh.sub, fakeUser._id);
    assert.equal(decodedRefresh.rememberDevice, true);
    assert.ok(expiresAt instanceof Date && expiresAt.getTime() > Date.now());
  });

  it('generates 4-digit numeric OTPs and compares hashes safely', () => {
    const otp = generateNumericOtp(4);
    assert.match(otp, /^\d{4}$/);
    const h1 = hashToken(otp);
    const h2 = hashToken(otp);
    assert.equal(safeEqualHex(h1, h2), true);
    assert.equal(safeEqualHex(h1, hashToken('0000')), otp === '0000');
  });
});

describe('CecilGo Express HTTP API (Smoke Tests)', () => {
  let server;
  let baseUrl;

  before(async () => {
    await new Promise((resolve) => {
      server = http.createServer(app).listen(0, '127.0.0.1', () => {
        const { port } = server.address();
        baseUrl = `http://127.0.0.1:${port}`;
        resolve();
      });
    });
  });

  after(async () => {
    await new Promise((resolve) => server.close(resolve));
  });

  it('GET /api/health returns 200 OK', async () => {
    const res = await fetch(`${baseUrl}/api/health`);
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.equal(body.service, 'cecilgo-backend');
  });

  it('POST /api/auth/register rejects invalid payload with 400', async () => {
    const res = await fetch(`${baseUrl}/api/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        role: 'invalid-role',
        fullName: 'A',
        mobile: '123',
        userId: 'bad',
        password: '123',
      }),
    });
    assert.equal(res.status, 400);
    const body = await res.json();
    assert.equal(body.success, false);
    assert.equal(body.code, 'INVALID_ROLE');
  });

  it('POST /api/auth/login rejects missing identifier with 400', async () => {
    const res = await fetch(`${baseUrl}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ role: 'manager', password: 'Password@1' }),
    });
    assert.equal(res.status, 400);
    const body = await res.json();
    assert.equal(body.code, 'MISSING_IDENTIFIER');
  });

  it('GET /api/auth/me rejects unauthenticated request with 401', async () => {
    const res = await fetch(`${baseUrl}/api/auth/me`);
    assert.equal(res.status, 401);
    const body = await res.json();
    assert.equal(body.code, 'UNAUTHORIZED');
  });

  it('GET /api/unknown returns 404 JSON', async () => {
    const res = await fetch(`${baseUrl}/api/does-not-exist`);
    assert.equal(res.status, 404);
    const body = await res.json();
    assert.equal(body.code, 'NOT_FOUND');
  });
});
