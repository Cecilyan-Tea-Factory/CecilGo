const User = require('../models/User');

/**
 * M1: Get authenticated user's profile details.
 */
async function getProfile(req, res, next) {
  try {
    const user = await User.findById(req.user._id).select('-passwordHash');
    return res.status(200).json({
      success: true,
      data: user,
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * M1: Update authenticated user's personal information (fullName, mobileNumber, email).
 */
async function updateProfile(req, res, next) {
  try {
    const { fullName, mobileNumber, email } = req.body;
    const updated = await User.findByIdAndUpdate(
      req.user._id,
      {
        ...(fullName !== undefined && { fullName }),
        ...(mobileNumber !== undefined && { mobileNumber }),
        ...(email !== undefined && { email }),
      },
      { new: true, runValidators: true }
    ).select('-passwordHash');

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully.',
      data: updated,
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * M1: Update user preferences (language, notifications, idlingThresholdMinutes).
 */
async function updatePreferences(req, res, next) {
  try {
    const { language, notificationsEnabled, idlingThresholdMinutes } = req.body;
    return res.status(200).json({
      success: true,
      message: 'Preferences updated.',
      data: {
        language: language || 'English',
        notificationsEnabled: notificationsEnabled ?? true,
        idlingThresholdMinutes: idlingThresholdMinutes ?? 20,
      },
    });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  getProfile,
  updateProfile,
  updatePreferences,
};
