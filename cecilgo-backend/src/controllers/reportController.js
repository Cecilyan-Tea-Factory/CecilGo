const TripReport = require('../models/TripReport');

/**
 * M6: Fetch trip history and route playback points, optionally filtered by vehicle.
 */
async function getRouteHistory(req, res, next) {
  try {
    const filter = {};
    if (req.query.vehicle) {
      filter.vehicleRegistration = req.query.vehicle;
    }

    const trips = await TripReport.find(filter).sort({ startTime: -1 }).limit(50);
    return res.status(200).json({ success: true, data: trips });
  } catch (err) {
    return next(err);
  }
}

/**
 * M7: Compute fuel consumption summary for the Reports view.
 */
async function getFuelSummary(req, res, next) {
  try {
    const summary = await TripReport.aggregate([
      {
        $group: {
          _id: '$vehicleRegistration',
          totalDistanceKm: { $sum: '$distanceKm' },
          totalFuelLitres: { $sum: '$fuelUsedLitres' },
          totalIdleMinutes: { $sum: '$idleMinutes' },
        },
      },
    ]);

    return res.status(200).json({ success: true, data: summary });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  getRouteHistory,
  getFuelSummary,
};
