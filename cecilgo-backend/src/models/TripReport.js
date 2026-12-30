const mongoose = require('mongoose');

const tripReportSchema = new mongoose.Schema(
  {
    vehicleRegistration: {
      type: String,
      required: true,
      index: true,
      trim: true,
    },
    driverName: {
      type: String,
      trim: true,
      default: '',
    },
    startTime: {
      type: Date,
      required: true,
    },
    endTime: {
      type: Date,
      required: true,
    },
    distanceKm: {
      type: Number,
      default: 0,
      min: 0,
    },
    idleMinutes: {
      type: Number,
      default: 0,
      min: 0,
    },
    fuelUsedLitres: {
      type: Number,
      default: 0,
      min: 0,
    },
    routePoints: [
      {
        latitude: Number,
        longitude: Number,
        recordedAt: Date,
      },
    ],
  },
  { timestamps: true }
);

module.exports = mongoose.model('TripReport', tripReportSchema);
