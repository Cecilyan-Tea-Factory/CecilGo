const UNIQUE_ID_REGEX = /^(?=.*[A-Za-z])(?=.*\d)[A-Za-z0-9-]+$/;
const SPECIAL_CHAR_REGEX = /[^A-Za-z0-9\s]/;
const ALLOWED_ROLES = ['manager', 'admin', 'viewer'];
const SELF_REGISTER_ROLES = ['manager', 'admin'];

/**
 * Normalizes Sri Lanka mobile numbers into '+94 XXXXXXXXX' format,
 * matching the Flutter mobile app's payload convention.
 * Returns null if the input is not a valid 9- or 10-digit SL mobile number.
 */
function normalizeSriLankaMobile(raw) {
  if (typeof raw !== 'string') return null;
  let digits = raw.replace(/\D/g, '');

  if (digits.length === 11 && digits.startsWith('94')) {
    digits = digits.slice(2);
  } else if (digits.length === 12 && digits.startsWith('940')) {
    digits = digits.slice(3);
  }

  if (digits.length === 10 && digits.startsWith('0')) {
    digits = digits.slice(1);
  }

  if (digits.length !== 9) {
    return null;
  }

  return `+94 ${digits}`;
}

function isValidUserId(raw) {
  if (typeof raw !== 'string') return false;
  return UNIQUE_ID_REGEX.test(raw.trim());
}

function normalizeUserId(raw) {
  if (typeof raw !== 'string') return '';
  return raw.trim().toUpperCase();
}

function isValidPassword(value) {
  if (typeof value !== 'string') return false;
  return value.length >= 8 && SPECIAL_CHAR_REGEX.test(value);
}

function isLikelyMobileIdentifier(raw) {
  if (typeof raw !== 'string') return false;
  const trimmed = raw.trim();
  if (trimmed.startsWith('+94')) return true;
  // Pure digits/spaces/hyphens without letters
  if (!/[A-Za-z]/.test(trimmed)) {
    return normalizeSriLankaMobile(trimmed) !== null;
  }
  return false;
}

module.exports = {
  UNIQUE_ID_REGEX,
  SPECIAL_CHAR_REGEX,
  ALLOWED_ROLES,
  SELF_REGISTER_ROLES,
  normalizeSriLankaMobile,
  isValidUserId,
  normalizeUserId,
  isValidPassword,
  isLikelyMobileIdentifier,
};
