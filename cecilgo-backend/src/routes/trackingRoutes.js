const express = require('express');
const trackingController = require('../controllers/trackingController');
const { authenticate } = require('../middleware/authMiddleware');

const router = express.Router();

// Hardware device ingestion endpoint (add IMEI/device key middleware before production)
router.post('/ingest', trackingController.ingestTelemetry);

// Authenticated mobile client live map endpoint
router.get('/live', authenticate, trackingController.getLiveLocations);

module.exports = router;
