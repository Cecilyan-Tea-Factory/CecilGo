const mongoose = require('mongoose');

const gpsTelemetrySchema = new mongoose.Schema(
  {
    imei: {
      type: String,
      required: true,
      index: true,
      trim: true,
    },
    vehicleRegistration: {
      type: String,
      trim: true,
      default: '',
    },
    latitude: {
      type: Number,
      required: true,
      min: -90,
      max: 90,
    },
    longitude: {
      type: Number,
      required: true,
      min: -180,
      max: 180,
    },
    speedKmh: {
      type: Number,
      default: 0,
      min: 0,
    },
    heading: {
      type: Number,
      default: 0,
      min: 0,
      max: 360,
    },
    ignitionOn: {
      type: Boolean,
      default: true,
    },
    recordedAt: {
      type: Date,
      default: Date.now,
      index: true,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('GpsTelemetry', gpsTelemetrySchema);
