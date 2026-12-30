const GpsTelemetry = require('../models/GpsTelemetry');

/**
 * M4: Ingest incoming GPS hardware telemetry payload.
 */
async function ingestTelemetry(req, res, next) {
  try {
    const record = await GpsTelemetry.create(req.body);
    return res.status(201).json({ success: true, data: record });
  } catch (err) {
    return next(err);
  }
}

/**
 * M5: Fetch the latest known location per vehicle IMEI.
 */
async function getLiveLocations(req, res, next) {
  try {
    const latest = await GpsTelemetry.aggregate([
      { $sort: { recordedAt: -1 } },
      {
        $group: {
          _id: '$imei',
          imei: { $first: '$imei' },
          vehicleRegistration: { $first: '$vehicleRegistration' },
          latitude: { $first: '$latitude' },
          longitude: { $first: '$longitude' },
          speedKmh: { $first: '$speedKmh' },
          ignitionOn: { $first: '$ignitionOn' },
          recordedAt: { $first: '$recordedAt' },
        },
      },
    ]);

    return res.status(200).json({ success: true, data: latest });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  ingestTelemetry,
  getLiveLocations,
};
