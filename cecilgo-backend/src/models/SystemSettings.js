const mongoose = require('mongoose');

const systemSettingsSchema = new mongoose.Schema(
  {
    gpsUpdateIntervalSec: {
      type: Number,
      default: 15,
      min: 5,
    },
    idleThresholdMinutes: {
      type: Number,
      default: 20,
      min: 1,
    },
    dataRetentionDays: {
      type: Number,
      default: 90,
      min: 7,
    },
    notificationsEnabled: {
      type: Boolean,
      default: true,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('SystemSettings', systemSettingsSchema);
