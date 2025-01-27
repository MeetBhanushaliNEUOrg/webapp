const express = require('express');
const router = express.Router();
const HealthCheck = require('../models/healthCheck');
const checkPayload = require('../middleware/checkPayload');
const sequelize = require('../config/database');

router.get('/healthz', checkPayload, async (req, res) => {
    res.set({
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'X-Content-Type-Options': 'nosniff'
    });

    try {
        await sequelize.authenticate();
        await HealthCheck.create({
            datetime: new Date()
        });
        res.status(200).end();
    } catch (error) {
        res.status(503).end();
    }
});

router.all('/healthz', (req, res) => {
    res.set({
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'X-Content-Type-Options': 'nosniff'
    });
    res.status(405).end();
});

module.exports = router;