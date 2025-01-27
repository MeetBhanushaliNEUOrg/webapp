require('dotenv').config();
const express = require('express');
const sequelize = require('./config/database');
const healthCheckRoutes = require('./routes/healthCheck');

const app = express();
const port = process.env.PORT || 8080;

app.use('/', healthCheckRoutes);

const startServer = async () => {
    try {
        await sequelize.sync();
        app.listen(port, () => {
            console.log(`Server running on port ${port}`);
        });
    } catch (err) {
        console.error('Unable to start server:', err);
    }
}

startServer();