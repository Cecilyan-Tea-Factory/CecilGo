const express = require('express');
const reportController = require('../controllers/reportController');
const { authenticate } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(authenticate);

router.get('/history', reportController.getRouteHistory);
router.get('/fuel-summary', reportController.getFuelSummary);

module.exports = router;
