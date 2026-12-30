const Vehicle = require('../models/Vehicle');
const FuelLog = require('../models/FuelLog');

/**
 * M2: List all registered factory vehicles.
 */
async function listVehicles(req, res, next) {
  try {
    const vehicles = await Vehicle.find().sort({ createdAt: -1 });
    return res.status(200).json({ success: true, data: vehicles });
  } catch (err) {
    return next(err);
  }
}

/**
 * M2: Register a new vehicle.
 */
async function createVehicle(req, res, next) {
  try {
    const vehicle = await Vehicle.create(req.body);
    return res.status(201).json({ success: true, data: vehicle });
  } catch (err) {
    return next(err);
  }
}

/**
 * M2: Record a fuel fill entry for a vehicle.
 */
async function createFuelLog(req, res, next) {
  try {
    const log = await FuelLog.create({
      vehicle: req.params.vehicleId,
      litresFilled: req.body.litresFilled,
      costLkr: req.body.costLkr,
      odometerKm: req.body.odometerKm,
      loggedBy: req.user?._id,
    });
    return res.status(201).json({ success: true, data: log });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  listVehicles,
  createVehicle,
  createFuelLog,
};
