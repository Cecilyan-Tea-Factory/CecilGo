const express = require('express');
const vehicleController = require('../controllers/vehicleController');
const { authenticate, authorizeRoles } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate);

router.get('/', vehicleController.listVehicles);
router.post('/', authorizeRoles('admin'), vehicleController.createVehicle);
router.post('/:vehicleId/fuel-logs', vehicleController.createFuelLog);

module.exports = router;
