require('dotenv').config();
const express = require('express');
const sequelize = require('./config/database');
const healthCheckRoutes = require('./routes/healthCheck');

const app = express();
const server = require('http').createServer(app);

const port = process.env.PORT || 8080;

app.use(express.json());
app.use('/', healthCheckRoutes);

const startServer = async () => {
    try {
        await sequelize.authenticate();
        await sequelize.sync();
    } catch {
        console.log('Unable to connect to DB.');
    }
}

if(process.env.NODE_ENV !== 'test') {
    app.listen(port, () => {
        console.log(`Server running on port ${port}`);
    });

    startServer();
}

module.exports = server;