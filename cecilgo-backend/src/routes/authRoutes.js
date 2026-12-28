const express = require('express');
const { rateLimit } = require('express-rate-limit');
const authController = require('../controllers/authController');
const { authenticate, authorizeRoles } = require('../middleware/authMiddleware');

const router = express.Router();

const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  limit: 30,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    success: false,
    code: 'TOO_MANY_REQUESTS',
    message: 'Too many authentication requests. Please try again later.',
  },
});

const otpLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    success: false,
    code: 'TOO_MANY_OTP_REQUESTS',
    message: 'Too many OTP requests. Please wait before trying again.',
  },
});

// Public auth routes matching Flutter mobile screens
router.post('/register', authLimiter, authController.register);
router.post('/login', authLimiter, authController.login);
router.post('/refresh', authLimiter, authController.refreshSession);

// Forgot password & OTP verification flow
router.post(
  '/forgot-password/send-otp',
  otpLimiter,
  authController.sendForgotPasswordOtp
);
router.post(
  '/forgot-password/verify-otp',
  authLimiter,
  authController.verifyForgotPasswordOtp
);
router.post(
  '/forgot-password/reset-password',
  authLimiter,
  authController.resetPassword
);

// Protected session & Admin provisioning routes
router.get('/me', authenticate, authController.getProfile);
router.post('/logout', authenticate, authController.logout);
router.post(
  '/preapprove-user-id',
  authenticate,
  authorizeRoles('admin'),
  authController.preapproveUserId
);

module.exports = router;
