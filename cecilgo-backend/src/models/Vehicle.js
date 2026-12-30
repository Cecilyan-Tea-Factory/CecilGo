const mongoose = require('mongoose');

const vehicleSchema = new mongoose.Schema(
  {
    registrationNumber: {
      type: String,
      required: true,
      unique: true,
      trim: true,
      uppercase: true,
    },
    vehicleType: {
      type: String,
      required: true,
      enum: ['Cargo Truck', 'Bulk Van', 'Leaf Carrier', 'Utility Van'],
      default: 'Cargo Truck',
    },
    status: {
      type: String,
      enum: ['Active', 'Idle', 'Maintenance', 'Offline'],
      default: 'Active',
    },
    gpsTrackerNo: {
      type: String,
      required: true,
      unique: true,
      trim: true,
    },
    assignedDriverName: {
      type: String,
      trim: true,
      default: '',
    },
    mileageKmPerLitre: {
      type: Number,
      min: 0,
      default: 0,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Vehicle', vehicleSchema);
