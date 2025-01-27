const checkPayload = (req, res, next) => {
    // Check query parameters
    if (req.query && Object.keys(req.query).length > 0) {
        return res.status(400).end();
    }

    // Check body
    if (req.body && Object.keys(req.body).length > 0) {
        return res.status(400).end();
    }

    next();
};

module.exports = checkPayload;