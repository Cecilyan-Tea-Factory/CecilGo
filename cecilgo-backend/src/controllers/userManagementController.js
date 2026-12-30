const User = require('../models/User');
const Driver = require('../models/Driver');

/**
 * M3: List system users (Admins & Estate Managers) and Drivers.
 */
async function listManagedUsers(req, res, next) {
  try {
    const [users, drivers] = await Promise.all([
      User.find().select('-passwordHash').sort({ createdAt: -1 }),
      Driver.find().sort({ createdAt: -1 }),
    ]);

    return res.status(200).json({
      success: true,
      data: { users, drivers },
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * M3: Create a new Driver record (drivers do not log in to CecilGo directly).
 */
async function createDriver(req, res, next) {
  try {
    const driver = await Driver.create(req.body);
    return res.status(201).json({ success: true, data: driver });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  listManagedUsers,
  createDriver,
};
