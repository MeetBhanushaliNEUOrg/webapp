const express = require('express');
const router = express.Router();
const HealthCheck = require('../models/healthCheck');
const { logRequest, logError } = require('../config/logger');
const checkPayload = require('../middleware/checkPayload');
const sequelize = require('../config/database');
const metricsCollector = require('../config/metrics');

const setHeaders = (req, res, next) => {
    res.setHeader('Cache-Control', 'no-cache, no-store, must-revalidate');
    res.setHeader('Pragma', 'no-cache');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    next();
};

router.get('/healthz', checkPayload, setHeaders, async (req, res) => {

    const startTime = Date.now(); // Add start time tracking

    try {
        // Database record creation with performance tracking
        const dbStartTime = Date.now();
        await HealthCheck.create({
            datetime: new Date()
        });
        const dbDuration = Date.now() - dbStartTime;

        // Track database query performance
        await metricsCollector.trackDatabaseQuery('HealthCheckCreation', dbDuration);

        res.status(200).end();

        // Log request and track API metrics
        logRequest(req, res, 'Health Check', startTime);
        await metricsCollector.trackAPICall('HealthCheck', Date.now() - startTime);
    } catch (error) {
        // Comprehensive error logging
        logError(error, 'Health Check');
        await metricsCollector.trackAPICall('HealthCheck', Date.now() - startTime, 'error');
        res.status(503).end();
    }
});

router.all('/healthz', setHeaders, (req, res) => {
    const error = new Error(`Method ${req.method} not allowed on health endpoint`);
    logError(error, 'Health Check - Method Not Allowed');

    // Track the API call with error status
    metricsCollector.trackAPICall('HealthCheck', 0, 'error');

    res.status(405).end();
    next();
});

module.exports = router;