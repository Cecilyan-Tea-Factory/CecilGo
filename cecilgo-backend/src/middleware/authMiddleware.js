const User = require('../models/User');
const { verifyAccessToken } = require('../utils/tokens');
const { AppError } = require('./errorMiddleware');

async function authenticate(req, res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return next(
      new AppError(
        'Authorization token is required.',
        401,
        'UNAUTHORIZED'
      )
    );
  }

  const token = authHeader.slice(7).trim();
  let payload;
  try {
    payload = verifyAccessToken(token);
  } catch (err) {
    const code =
      err && err.name === 'TokenExpiredError' ? 'TOKEN_EXPIRED' : 'INVALID_TOKEN';
    return next(
      new AppError('Invalid or expired access token.', 401, code)
    );
  }

  const user = await User.findById(payload.sub);
  if (!user || !user.isActive) {
    return next(
      new AppError('User account is inactive or no longer exists.', 401, 'ACCOUNT_INACTIVE')
    );
  }

  req.user = user;
  return next();
}

function authorizeRoles(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user) {
      return next(new AppError('Authentication required.', 401, 'UNAUTHORIZED'));
    }

    if (!allowedRoles.includes(req.user.role)) {
      return next(
        new AppError(
          'You do not have permission to perform this action.',
          403,
          'FORBIDDEN'
        )
      );
    }

    return next();
  };
}

module.exports = {
  authenticate,
  authorizeRoles,
};
