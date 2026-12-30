const Alert = require('../models/Alert');
const SystemSettings = require('../models/SystemSettings');

/**
 * M7/M8: List recent fleet alerts.
 */
async function listAlerts(req, res, next) {
  try {
    const alerts = await Alert.find().sort({ createdAt: -1 }).limit(50);
    return res.status(200).json({ success: true, data: alerts });
  } catch (err) {
    return next(err);
  }
}

/**
 * M8: Get or initialize global system settings.
 */
async function getSettings(req, res, next) {
  try {
    let settings = await SystemSettings.findOne();
    if (!settings) {
      settings = await SystemSettings.create({});
    }
    return res.status(200).json({ success: true, data: settings });
  } catch (err) {
    return next(err);
  }
}

/**
 * M8: Update global system settings.
 */
async function updateSettings(req, res, next) {
  try {
    let settings = await SystemSettings.findOne();
    if (!settings) {
      settings = await SystemSettings.create(req.body);
    } else {
      Object.assign(settings, req.body);
      await settings.save();
    }
    return res.status(200).json({ success: true, data: settings });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  listAlerts,
  getSettings,
  updateSettings,
};
