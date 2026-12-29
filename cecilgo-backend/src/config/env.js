const dotenv = require('dotenv');

dotenv.config();

const toInt = (value, fallback) => {
  const parsed = Number.parseInt(value, 10);
  return Number.isNaN(parsed) ? fallback : parsed;
};

const env = {
  port: toInt(process.env.PORT, 5000),
  nodeEnv: process.env.NODE_ENV || 'development',
  isDev: (process.env.NODE_ENV || 'development') !== 'production',
  mongoUri: process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/cecilgo',
  corsOrigin: process.env.CORS_ORIGIN || '*',
  jwtAccessSecret:
    process.env.JWT_ACCESS_SECRET || 'dev_cecilgo_access_secret_change_me',
  jwtRefreshSecret:
    process.env.JWT_REFRESH_SECRET || 'dev_cecilgo_refresh_secret_change_me',
  jwtAccessExpiresIn: process.env.JWT_ACCESS_EXPIRES_IN || '15m',
  jwtRefreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '1d',
  jwtRememberExpiresIn: process.env.JWT_REMEMBER_EXPIRES_IN || '30d',
  maxFailedLoginAttempts: toInt(process.env.MAX_FAILED_LOGIN_ATTEMPTS, 5),
  accountLockMinutes: toInt(process.env.ACCOUNT_LOCK_MINUTES, 15),
  otpExpiresMinutes: toInt(process.env.OTP_EXPIRES_MINUTES, 5),
  otpResendCooldownSeconds: toInt(process.env.OTP_RESEND_COOLDOWN_SECONDS, 30),
  otpMaxAttempts: toInt(process.env.OTP_MAX_ATTEMPTS, 5),
  resetTokenExpiresMinutes: toInt(process.env.RESET_TOKEN_EXPIRES_MINUTES, 10),
  requirePreapprovedUserId:
    String(process.env.REQUIRE_PREAPPROVED_USER_ID || 'false').toLowerCase() ===
    'true',
  // SMS Gateway Configuration ('console' | 'notify_lk' | 'text_lk' | 'twilio')
  smsProvider: process.env.SMS_PROVIDER || 'console',
  notifyLkUserId: process.env.NOTIFY_LK_USER_ID || '',
  notifyLkApiKey: process.env.NOTIFY_LK_API_KEY || '',
  notifyLkSenderId: process.env.NOTIFY_LK_SENDER_ID || 'NotifyDEMO',
  textLkApiToken: process.env.TEXT_LK_API_TOKEN || '',
  textLkSenderId: process.env.TEXT_LK_SENDER_ID || 'TextLKDemo',
  twilioAccountSid: process.env.TWILIO_ACCOUNT_SID || '',
  twilioAuthToken: process.env.TWILIO_AUTH_TOKEN || '',
  twilioFromNumber: process.env.TWILIO_FROM_NUMBER || '',
};

if (!env.isDev) {
  if (
    !process.env.JWT_ACCESS_SECRET ||
    !process.env.JWT_REFRESH_SECRET ||
    !process.env.MONGO_URI
  ) {
    throw new Error(
      'Missing required production environment variables: MONGO_URI, JWT_ACCESS_SECRET, JWT_REFRESH_SECRET'
    );
  }
}

module.exports = env;
