const bcrypt = require('bcryptjs');
const env = require('../config/env');
const User = require('../models/User');
const OtpVerification = require('../models/OtpVerification');
const PreApprovedUserId = require('../models/PreApprovedUserId');
const smsService = require('../services/smsService');
const { AppError } = require('../middleware/errorMiddleware');
const {
  ALLOWED_ROLES,
  SELF_REGISTER_ROLES,
  normalizeSriLankaMobile,
  isValidUserId,
  normalizeUserId,
  isValidPassword,
  isLikelyMobileIdentifier,
} = require('../utils/validators');
const {
  hashToken,
  generateAccessToken,
  generateRefreshToken,
  verifyRefreshToken,
  generateNumericOtp,
  generateResetToken,
  safeEqualHex,
} = require('../utils/tokens');

const BCRYPT_ROUNDS = 12;
const MAX_ACTIVE_SESSIONS = 10;

async function issueAuthSession(user, rememberDevice = false) {
  const accessToken = generateAccessToken(user);
  const { token: refreshToken, expiresAt } = generateRefreshToken(
    user,
    rememberDevice
  );

  const now = new Date();
  const activeTokens = (user.refreshTokens || []).filter(
    (entry) => entry.expiresAt > now
  );
  activeTokens.push({
    tokenHash: hashToken(refreshToken),
    rememberDevice: Boolean(rememberDevice),
    expiresAt,
    createdAt: now,
  });

  // Cap stored refresh tokens per user to prevent unbounded growth
  user.refreshTokens = activeTokens.slice(-MAX_ACTIVE_SESSIONS);
  user.lastLoginAt = now;
  await user.save();

  return {
    accessToken,
    refreshToken,
    expiresIn: env.jwtAccessExpiresIn,
  };
}

/**
 * POST /api/auth/register
 * Matches Flutter RegisterScreen payload:
 * { role, fullName, mobile, userId, password }
 */
async function register(req, res) {
  const { role, fullName, mobile, userId, password } = req.body || {};

  const normalizedRole = typeof role === 'string' ? role.trim().toLowerCase() : '';
  if (!SELF_REGISTER_ROLES.includes(normalizedRole)) {
    throw new AppError(
      'Role must be either "manager" or "admin".',
      400,
      'INVALID_ROLE'
    );
  }

  const trimmedName = typeof fullName === 'string' ? fullName.trim() : '';
  if (trimmedName.length < 2) {
    throw new AppError(
      'Please enter your full name (at least 2 characters).',
      400,
      'INVALID_FULL_NAME'
    );
  }

  const normalizedMobile = normalizeSriLankaMobile(mobile);
  if (!normalizedMobile) {
    throw new AppError(
      'Enter a valid 9 or 10 digit Sri Lanka mobile number.',
      400,
      'INVALID_MOBILE'
    );
  }

  if (!isValidUserId(userId)) {
    throw new AppError(
      'Use a User ID with letters & numbers (e.g. MGR012).',
      400,
      'INVALID_USER_ID'
    );
  }
  const normalizedId = normalizeUserId(userId);

  if (!isValidPassword(password)) {
    throw new AppError(
      'Password needs 8+ characters and at least 1 special character.',
      400,
      'WEAK_PASSWORD'
    );
  }

  let preApprovedRecord = null;
  if (env.requirePreapprovedUserId) {
    preApprovedRecord = await PreApprovedUserId.findOne({
      userId: normalizedId,
      isClaimed: false,
    });

    if (!preApprovedRecord) {
      throw new AppError(
        'This User ID was not issued by an Admin or has already been registered.',
        403,
        'USER_ID_NOT_PREAPPROVED'
      );
    }

    if (preApprovedRecord.role !== normalizedRole) {
      throw new AppError(
        `This User ID is assigned to the ${preApprovedRecord.role} role.`,
        403,
        'ROLE_MISMATCH'
      );
    }
  }

  const existingUser = await User.findOne({
    $or: [{ userId: normalizedId }, { mobile: normalizedMobile }],
  });

  if (existingUser) {
    if (existingUser.userId === normalizedId) {
      throw new AppError(
        'An account with this User ID already exists.',
        409,
        'USER_ID_EXISTS'
      );
    }
    throw new AppError(
      'An account with this mobile number already exists.',
      409,
      'MOBILE_EXISTS'
    );
  }

  const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);

  const user = await User.create({
    userId: normalizedId,
    fullName: trimmedName,
    mobile: normalizedMobile,
    role: normalizedRole,
    passwordHash,
  });

  if (preApprovedRecord) {
    preApprovedRecord.isClaimed = true;
    preApprovedRecord.claimedBy = user._id;
    preApprovedRecord.claimedAt = new Date();
    await preApprovedRecord.save();
  }

  const tokens = await issueAuthSession(user, false);

  return res.status(201).json({
    success: true,
    message: 'Account registered successfully.',
    user: user.toSafeJSON(),
    ...tokens,
  });
}

/**
 * POST /api/auth/login
 * Matches Flutter LoginScreen payload:
 * { role, identifier, password, rememberDevice }
 * identifier can be either User ID (e.g. MGR-40) or mobile (+94 771234567).
 */
async function login(req, res) {
  const { role, identifier, password, rememberDevice = false } = req.body || {};

  if (typeof identifier !== 'string' || !identifier.trim()) {
    throw new AppError(
      'Enter your User ID or registered mobile number.',
      400,
      'MISSING_IDENTIFIER'
    );
  }

  if (typeof password !== 'string' || !password) {
    throw new AppError('Enter your password.', 400, 'MISSING_PASSWORD');
  }

  const normalizedRole =
    typeof role === 'string' && role.trim()
      ? role.trim().toLowerCase()
      : null;

  if (normalizedRole && !ALLOWED_ROLES.includes(normalizedRole)) {
    throw new AppError('Invalid user role selected.', 400, 'INVALID_ROLE');
  }

  let query;
  if (isLikelyMobileIdentifier(identifier)) {
    const normalizedMobile = normalizeSriLankaMobile(identifier);
    if (!normalizedMobile) {
      throw new AppError(
        'Enter a valid 9 or 10 digit mobile number.',
        400,
        'INVALID_MOBILE'
      );
    }
    query = { mobile: normalizedMobile };
  } else {
    if (!isValidUserId(identifier)) {
      throw new AppError(
        'Use an ID with letters & numbers (e.g. MGR-40).',
        400,
        'INVALID_USER_ID'
      );
    }
    query = { userId: normalizeUserId(identifier) };
  }

  const user = await User.findOne(query).select('+passwordHash +refreshTokens');
  if (!user) {
    throw new AppError(
      'Invalid credentials. Please check your ID/mobile and password.',
      401,
      'INVALID_CREDENTIALS'
    );
  }

  if (!user.isActive) {
    throw new AppError(
      'Your account is currently deactivated. Contact Tea Factory Admin.',
      403,
      'ACCOUNT_INACTIVE'
    );
  }

  if (user.isLocked()) {
    const retryAfterSeconds = Math.ceil(
      (user.lockUntil.getTime() - Date.now()) / 1000
    );
    throw new AppError(
      `Account temporarily locked due to too many failed attempts. Try again in ${Math.ceil(
        retryAfterSeconds / 60
      )} minute(s).`,
      423,
      'ACCOUNT_LOCKED',
      { retryAfterSeconds }
    );
  }

  const isMatch = await user.comparePassword(password);
  if (!isMatch) {
    user.failedLoginAttempts += 1;
    if (user.failedLoginAttempts >= env.maxFailedLoginAttempts) {
      user.lockUntil = new Date(
        Date.now() + env.accountLockMinutes * 60 * 1000
      );
    }
    await user.save();

    const remainingAttempts = Math.max(
      0,
      env.maxFailedLoginAttempts - user.failedLoginAttempts
    );
    throw new AppError(
      remainingAttempts > 0
        ? `Invalid credentials. ${remainingAttempts} attempt(s) remaining before lockout.`
        : `Account locked for ${env.accountLockMinutes} minutes due to failed login attempts.`,
      401,
      'INVALID_CREDENTIALS',
      { remainingAttempts }
    );
  }

  if (normalizedRole && user.role !== normalizedRole) {
    throw new AppError(
      `This account is registered under the "${user.role}" role. Please switch the role tab.`,
      403,
      'ROLE_MISMATCH'
    );
  }

  user.failedLoginAttempts = 0;
  user.lockUntil = null;

  const tokens = await issueAuthSession(user, Boolean(rememberDevice));

  return res.status(200).json({
    success: true,
    message: 'Login successful.',
    user: user.toSafeJSON(),
    ...tokens,
  });
}

/**
 * POST /api/auth/forgot-password/send-otp
 * Matches Flutter showForgotPasswordPopup onSendOtp / onResendOtp:
 * { mobile } (also accepts { phone } alias)
 */
async function sendForgotPasswordOtp(req, res) {
  const rawMobile = req.body?.mobile ?? req.body?.phone;
  const normalizedMobile = normalizeSriLankaMobile(rawMobile);
  if (!normalizedMobile) {
    throw new AppError(
      'Enter a valid 9 or 10 digit mobile number.',
      400,
      'INVALID_MOBILE'
    );
  }

  const user = await User.findOne({ mobile: normalizedMobile });
  if (!user || !user.isActive) {
    throw new AppError(
      'No active account is registered with this mobile number.',
      404,
      'USER_NOT_FOUND'
    );
  }

  const now = new Date();
  const existingOtp = await OtpVerification.findOne({
    mobile: normalizedMobile,
  });

  if (existingOtp && existingOtp.lastSentAt) {
    const elapsedSeconds = Math.floor(
      (now.getTime() - existingOtp.lastSentAt.getTime()) / 1000
    );
    if (elapsedSeconds < env.otpResendCooldownSeconds) {
      const retryAfterSeconds = env.otpResendCooldownSeconds - elapsedSeconds;
      throw new AppError(
        `Please wait ${retryAfterSeconds}s before requesting another code.`,
        429,
        'OTP_COOLDOWN',
        { retryAfterSeconds }
      );
    }
  }

  const otpCode = generateNumericOtp(4);
  const codeHash = hashToken(`${normalizedMobile}:${otpCode}`);
  const expiresAt = new Date(
    now.getTime() + env.otpExpiresMinutes * 60 * 1000
  );

  await OtpVerification.findOneAndUpdate(
    { mobile: normalizedMobile },
    {
      mobile: normalizedMobile,
      codeHash,
      attempts: 0,
      lastSentAt: now,
      expiresAt,
      verifiedAt: null,
      resetTokenHash: null,
      resetTokenExpiresAt: null,
    },
    { upsert: true, returnDocument: 'after' }
  );

  let smsResult;
  try {
    smsResult = await smsService.sendOtpSms(normalizedMobile, otpCode);
  } catch (smsError) {
    console.error('[SMS ERROR]', smsError.message);
    throw new AppError(
      'Unable to deliver SMS verification code right now. Please try again shortly.',
      502,
      'SMS_DELIVERY_FAILED'
    );
  }

  const response = {
    success: true,
    message: smsResult.delivered
      ? `4-digit verification code sent via SMS to ${normalizedMobile}.`
      : `4-digit verification code generated for ${normalizedMobile} (dev preview mode).`,
    mobile: normalizedMobile,
    smsProvider: smsResult.provider,
    resendCooldownSeconds: env.otpResendCooldownSeconds,
    expiresInSeconds: env.otpExpiresMinutes * 60,
  };

  if (env.isDev && !smsResult.delivered) {
    response.devOtp = otpCode;
  }

  return res.status(200).json(response);
}

/**
 * POST /api/auth/forgot-password/verify-otp
 * Matches Flutter showForgotPasswordPopup onVerifyOtp(phone, code):
 * { mobile, code } (also accepts { phone, otp })
 */
async function verifyForgotPasswordOtp(req, res) {
  const rawMobile = req.body?.mobile ?? req.body?.phone;
  const rawCode = req.body?.code ?? req.body?.otp;

  const normalizedMobile = normalizeSriLankaMobile(rawMobile);
  if (!normalizedMobile) {
    throw new AppError(
      'Enter a valid 9 or 10 digit mobile number.',
      400,
      'INVALID_MOBILE'
    );
  }

  const code = String(rawCode || '').trim();
  if (!/^\d{4}$/.test(code)) {
    throw new AppError(
      'Enter the 4-digit verification code.',
      400,
      'INVALID_OTP_FORMAT'
    );
  }

  const record = await OtpVerification.findOne({ mobile: normalizedMobile });
  if (!record || record.expiresAt.getTime() <= Date.now()) {
    throw new AppError(
      'Verification code has expired. Please request a new code.',
      400,
      'OTP_EXPIRED'
    );
  }

  if (record.attempts >= env.otpMaxAttempts) {
    throw new AppError(
      'Too many invalid OTP attempts. Please request a new verification code.',
      429,
      'OTP_ATTEMPTS_EXCEEDED'
    );
  }

  const expectedHash = hashToken(`${normalizedMobile}:${code}`);
  if (!safeEqualHex(record.codeHash, expectedHash)) {
    record.attempts += 1;
    await record.save();

    const remainingAttempts = Math.max(0, env.otpMaxAttempts - record.attempts);
    throw new AppError(
      'Incorrect verification code. Please try again.',
      400,
      'INVALID_OTP',
      { remainingAttempts }
    );
  }

  const resetToken = generateResetToken();
  const resetTokenExpiresAt = new Date(
    Date.now() + env.resetTokenExpiresMinutes * 60 * 1000
  );

  record.verifiedAt = new Date();
  record.resetTokenHash = hashToken(resetToken);
  record.resetTokenExpiresAt = resetTokenExpiresAt;
  await record.save();

  return res.status(200).json({
    success: true,
    verified: true,
    message: 'Verification code confirmed.',
    mobile: normalizedMobile,
    resetToken,
    resetTokenExpiresInSeconds: env.resetTokenExpiresMinutes * 60,
  });
}

/**
 * POST /api/auth/forgot-password/reset-password
 * Matches Flutter CreateNewPasswordScreen:
 * { mobile, resetToken, newPassword }
 */
async function resetPassword(req, res) {
  const rawMobile = req.body?.mobile ?? req.body?.phone;
  const { resetToken, newPassword } = req.body || {};

  const normalizedMobile = normalizeSriLankaMobile(rawMobile);
  if (!normalizedMobile) {
    throw new AppError(
      'Enter a valid 9 or 10 digit mobile number.',
      400,
      'INVALID_MOBILE'
    );
  }

  if (typeof resetToken !== 'string' || !resetToken.trim()) {
    throw new AppError(
      'Reset authorization token is required.',
      400,
      'MISSING_RESET_TOKEN'
    );
  }

  if (!isValidPassword(newPassword)) {
    throw new AppError(
      'Password needs 8+ characters and at least 1 special character.',
      400,
      'WEAK_PASSWORD'
    );
  }

  const record = await OtpVerification.findOne({ mobile: normalizedMobile });
  if (
    !record ||
    !record.resetTokenHash ||
    !record.resetTokenExpiresAt ||
    record.resetTokenExpiresAt.getTime() <= Date.now()
  ) {
    throw new AppError(
      'Password reset session expired. Please verify your OTP again.',
      400,
      'RESET_TOKEN_EXPIRED'
    );
  }

  if (!safeEqualHex(record.resetTokenHash, hashToken(resetToken.trim()))) {
    throw new AppError(
      'Invalid password reset token.',
      401,
      'INVALID_RESET_TOKEN'
    );
  }

  const user = await User.findOne({ mobile: normalizedMobile }).select(
    '+passwordHash +refreshTokens'
  );
  if (!user) {
    throw new AppError('User account not found.', 404, 'USER_NOT_FOUND');
  }

  user.passwordHash = await bcrypt.hash(newPassword, BCRYPT_ROUNDS);
  user.failedLoginAttempts = 0;
  user.lockUntil = null;
  user.refreshTokens = []; // Invalidate all active sessions after password change
  await user.save();

  await OtpVerification.deleteOne({ _id: record._id });

  return res.status(200).json({
    success: true,
    message: 'Password has been reset successfully. You can now log in.',
  });
}

/**
 * POST /api/auth/refresh
 * Rotates refresh token and returns a new access + refresh token pair.
 */
async function refreshSession(req, res) {
  const { refreshToken } = req.body || {};
  if (typeof refreshToken !== 'string' || !refreshToken.trim()) {
    throw new AppError(
      'Refresh token is required.',
      400,
      'MISSING_REFRESH_TOKEN'
    );
  }

  let payload;
  try {
    payload = verifyRefreshToken(refreshToken.trim());
  } catch {
    throw new AppError(
      'Invalid or expired refresh token.',
      401,
      'INVALID_REFRESH_TOKEN'
    );
  }

  const user = await User.findById(payload.sub).select('+refreshTokens');
  if (!user || !user.isActive) {
    throw new AppError('User account is inactive.', 401, 'ACCOUNT_INACTIVE');
  }

  const incomingHash = hashToken(refreshToken.trim());
  const now = new Date();
  const matchedIndex = (user.refreshTokens || []).findIndex(
    (entry) => entry.tokenHash === incomingHash && entry.expiresAt > now
  );

  if (matchedIndex === -1) {
    throw new AppError(
      'Refresh session has been revoked or expired.',
      401,
      'SESSION_REVOKED'
    );
  }

  const rememberDevice = user.refreshTokens[matchedIndex].rememberDevice;
  user.refreshTokens.splice(matchedIndex, 1);

  const tokens = await issueAuthSession(user, rememberDevice);

  return res.status(200).json({
    success: true,
    user: user.toSafeJSON(),
    ...tokens,
  });
}

/**
 * POST /api/auth/logout
 * Revokes the current refresh token (or all devices if allDevices: true).
 */
async function logout(req, res) {
  const { refreshToken, allDevices = false } = req.body || {};
  const user = await User.findById(req.user._id).select('+refreshTokens');

  if (!user) {
    return res.status(200).json({ success: true, message: 'Logged out.' });
  }

  if (allDevices) {
    user.refreshTokens = [];
  } else if (typeof refreshToken === 'string' && refreshToken.trim()) {
    const targetHash = hashToken(refreshToken.trim());
    user.refreshTokens = (user.refreshTokens || []).filter(
      (entry) => entry.tokenHash !== targetHash
    );
  }

  await user.save();

  return res.status(200).json({
    success: true,
    message: allDevices
      ? 'Logged out from all devices.'
      : 'Logged out successfully.',
  });
}

/**
 * GET /api/auth/me
 */
async function getProfile(req, res) {
  return res.status(200).json({
    success: true,
    user: req.user.toSafeJSON(),
  });
}

/**
 * POST /api/auth/preapprove-user-id (Admin only)
 * Issues a User ID for a new Manager/Admin/Viewer to register with.
 */
async function preapproveUserId(req, res) {
  const { userId, role } = req.body || {};

  if (!isValidUserId(userId)) {
    throw new AppError(
      'Use a User ID with letters & numbers (e.g. MGR012).',
      400,
      'INVALID_USER_ID'
    );
  }

  const normalizedRole = typeof role === 'string' ? role.trim().toLowerCase() : '';
  if (!ALLOWED_ROLES.includes(normalizedRole)) {
    throw new AppError(
      'Role must be "admin", "manager", or "viewer".',
      400,
      'INVALID_ROLE'
    );
  }

  const normalizedId = normalizeUserId(userId);
  const existingUser = await User.findOne({ userId: normalizedId });
  if (existingUser) {
    throw new AppError(
      'A user with this User ID is already registered.',
      409,
      'USER_ID_EXISTS'
    );
  }

  const record = await PreApprovedUserId.create({
    userId: normalizedId,
    role: normalizedRole,
    assignedBy: req.user._id,
  });

  return res.status(201).json({
    success: true,
    message: `Pre-approved User ID ${record.userId} for role "${record.role}".`,
    preApproved: {
      id: record._id.toString(),
      userId: record.userId,
      role: record.role,
      isClaimed: record.isClaimed,
      createdAt: record.createdAt,
    },
  });
}

module.exports = {
  register,
  login,
  sendForgotPasswordOtp,
  verifyForgotPasswordOtp,
  resetPassword,
  refreshSession,
  logout,
  getProfile,
  preapproveUserId,
};
