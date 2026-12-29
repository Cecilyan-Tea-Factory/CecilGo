const env = require('../config/env');

/**
 * Formats '+94 771234567' into '94771234567' (international digits without '+').
 */
function toInternationalDigits(normalizedMobile) {
  return String(normalizedMobile || '').replace(/\D/g, '');
}

/**
 * Sends a 4-digit OTP SMS using the configured SMS_PROVIDER:
 * - 'console' (default): logs OTP to server console (for local/dev testing)
 * - 'notify_lk': Sri Lanka Notify.lk SMS API
 * - 'text_lk': Sri Lanka Text.lk SMS API
 * - 'twilio': Twilio Programmable SMS API
 */
async function sendOtpSms(normalizedMobile, otpCode) {
  const provider = (env.smsProvider || 'console').toLowerCase();
  const message = `CecilGo verification code: ${otpCode}. Valid for ${env.otpExpiresMinutes} minutes. Do not share this code.`;

  if (provider === 'console') {
    console.log(
      `[OTP] Password reset code for ${normalizedMobile}: ${otpCode} (expires in ${env.otpExpiresMinutes}m)`
    );
    return { provider: 'console', delivered: false };
  }

  if (provider === 'notify_lk') {
    if (!env.notifyLkUserId || !env.notifyLkApiKey) {
      throw new Error(
        'Notify.lk SMS gateway is selected but NOTIFY_LK_USER_ID or NOTIFY_LK_API_KEY is missing in .env.'
      );
    }

    const params = new URLSearchParams({
      user_id: env.notifyLkUserId,
      api_key: env.notifyLkApiKey,
      sender_id: env.notifyLkSenderId || 'NotifyDEMO',
      to: toInternationalDigits(normalizedMobile),
      message,
    });

    const response = await fetch('https://app.notify.lk/api/v1/send', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: params.toString(),
    });

    const payload = await response.json().catch(() => ({}));
    if (!response.ok || payload.status === 'error') {
      throw new Error(
        `Notify.lk SMS failed: ${payload.data || payload.message || response.statusText}`
      );
    }

    console.log(`[SMS:notify_lk] OTP sent to ${normalizedMobile}`);
    return { provider: 'notify_lk', delivered: true };
  }

  if (provider === 'text_lk') {
    if (!env.textLkApiToken) {
      throw new Error(
        'Text.lk SMS gateway is selected but TEXT_LK_API_TOKEN is missing in .env.'
      );
    }

    const response = await fetch('https://app.text.lk/api/v3/sms/send', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${env.textLkApiToken}`,
        'Content-Type': 'application/json',
        Accept: 'application/json',
      },
      body: JSON.stringify({
        recipient: toInternationalDigits(normalizedMobile),
        sender_id: env.textLkSenderId || 'TextLKDemo',
        type: 'plain',
        message,
      }),
    });

    const payload = await response.json().catch(() => ({}));
    if (!response.ok || payload.status === 'error') {
      throw new Error(
        `Text.lk SMS failed: ${payload.message || response.statusText}`
      );
    }

    console.log(`[SMS:text_lk] OTP sent to ${normalizedMobile}`);
    return { provider: 'text_lk', delivered: true };
  }

  if (provider === 'twilio') {
    if (!env.twilioAccountSid || !env.twilioAuthToken || !env.twilioFromNumber) {
      throw new Error(
        'Twilio SMS gateway is selected but TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, or TWILIO_FROM_NUMBER is missing in .env.'
      );
    }

    const toE164 = `+${toInternationalDigits(normalizedMobile)}`;
    const auth = Buffer.from(
      `${env.twilioAccountSid}:${env.twilioAuthToken}`
    ).toString('base64');

    const params = new URLSearchParams({
      To: toE164,
      From: env.twilioFromNumber,
      Body: message,
    });

    const response = await fetch(
      `https://api.twilio.com/2010-04-01/Accounts/${env.twilioAccountSid}/Messages.json`,
      {
        method: 'POST',
        headers: {
          Authorization: `Basic ${auth}`,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: params.toString(),
      }
    );

    const payload = await response.json().catch(() => ({}));
    if (!response.ok) {
      throw new Error(
        `Twilio SMS failed: ${payload.message || response.statusText}`
      );
    }

    console.log(`[SMS:twilio] OTP sent to ${toE164}`);
    return { provider: 'twilio', delivered: true };
  }

  throw new Error(`Unsupported SMS_PROVIDER: "${provider}".`);
}

module.exports = {
  sendOtpSms,
};
