const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const env = require('../config/env');

function hashToken(value) {
  return crypto.createHash('sha256').update(String(value)).digest('hex');
}

function generateAccessToken(user) {
  return jwt.sign(
    {
      sub: user._id.toString(),
      userId: user.userId,
      role: user.role,
    },
    env.jwtAccessSecret,
    { expiresIn: env.jwtAccessExpiresIn }
  );
}

function generateRefreshToken(user, rememberDevice = false) {
  const expiresIn = rememberDevice
    ? env.jwtRememberExpiresIn
    : env.jwtRefreshExpiresIn;

  const token = jwt.sign(
    {
      sub: user._id.toString(),
      role: user.role,
      rememberDevice: Boolean(rememberDevice),
      jti: crypto.randomBytes(16).toString('hex'),
    },
    env.jwtRefreshSecret,
    { expiresIn }
  );

  const decoded = jwt.decode(token);
  const expiresAt = new Date(decoded.exp * 1000);

  return { token, expiresAt };
}

function verifyAccessToken(token) {
  return jwt.verify(token, env.jwtAccessSecret);
}

function verifyRefreshToken(token) {
  return jwt.verify(token, env.jwtRefreshSecret);
}

function generateNumericOtp(digits = 4) {
  const min = 10 ** (digits - 1);
  const max = 10 ** digits;
  return String(crypto.randomInt(min, max));
}

function generateResetToken() {
  return crypto.randomBytes(32).toString('hex');
}

function safeEqualHex(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string' || a.length !== b.length) {
    return false;
  }
  return crypto.timingSafeEqual(Buffer.from(a, 'utf8'), Buffer.from(b, 'utf8'));
}

module.exports = {
  hashToken,
  generateAccessToken,
  generateRefreshToken,
  verifyAccessToken,
  verifyRefreshToken,
  generateNumericOtp,
  generateResetToken,
  safeEqualHex,
};
