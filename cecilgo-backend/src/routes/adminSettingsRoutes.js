const express = require('express');
const adminSettingsController = require('../controllers/adminSettingsController');
const { authenticate, authorizeRoles } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate);

router.get('/alerts', adminSettingsController.listAlerts);
router.get('/settings', authorizeRoles('admin'), adminSettingsController.getSettings);
router.patch('/settings', authorizeRoles('admin'), adminSettingsController.updateSettings);

module.exports = router;
