const mongoose = require('mongoose');

const fuelLogSchema = new mongoose.Schema(
  {
    vehicle: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Vehicle',
      required: true,
    },
    litresFilled: {
      type: Number,
      required: true,
      min: 0.1,
    },
    costLkr: {
      type: Number,
      required: true,
      min: 0,
    },
    odometerKm: {
      type: Number,
      min: 0,
      default: 0,
    },
    loggedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    loggedAt: {
      type: Date,
      default: Date.now,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('FuelLog', fuelLogSchema);
