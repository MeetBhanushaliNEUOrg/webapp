const { logError } = require('../config/logger');

const checkPayload = (req, res, next) => {
    // Check query parameters
    if (req.query && Object.keys(req.query).length > 0) {
        const error = new Error('Request contains query parameters');
        logError(error, 'Health Check - Bad Request');
        return res.status(400).end();
    }

    // Check body
    if (req.body && Object.keys(req.body).length > 0) {
        const error = new Error('Request contains body payload');
        logError(error, 'Health Check - Bad Request');
        return res.status(400).end();
    }

    next();
};

module.exports = checkPayload;