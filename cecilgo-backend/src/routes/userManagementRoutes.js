const express = require('express');
const userManagementController = require('../controllers/userManagementController');
const { authenticate, authorizeRoles } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate);
router.use(authorizeRoles('admin'));

router.get('/', userManagementController.listManagedUsers);
router.post('/drivers', userManagementController.createDriver);

module.exports = router;
