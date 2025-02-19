const request = require('supertest');
const { expect } = require('chai');
// process.env.NODE_ENV = 'test';
// require('dotenv').config({ path: '.env.test' });

const app = require('../app');
const sequelize = require('../config/database');

describe('Health Check API Tests', function() {
    let server;
    let isDBConnected = false;

    before(async function() {
        try {
            await sequelize.authenticate();
            await sequelize.sync();
            isDBConnected = true;
            console.log('Database is connected');
        } catch (error) {
            console.log('Database is not connected');
            console.log('Error: ', error);
            isDBConnected = false;
        }
        server = app.listen(3000);
    });

    // After testing close the server and DB connection
    after(async function() {
        if (server) server.close();
        if (isDBConnected) await sequelize.close();
    });

    describe('GET /healthz - Database Checks', function() {
        it('should handle database state appropriately by returning 200 or 503', function(done) {
            request(server)
                .get('/healthz')
                .expect('Cache-Control', 'no-cache, no-store, must-revalidate')
                .expect('Pragma', 'no-cache')
                .expect('X-Content-Type-Options', 'nosniff')
                .expect(isDBConnected ? 200 : 503)
                .end(function(err, res) {
                if (err) return done(err);
                expect(res.body).to.be.empty;
                done();
            });
        });
    });

    // Failure scenarios
    describe('GET /healthz - Failure', function() {
        it('should return 400 for request with query parameters', function(done) {
            request(server)
                .get('/healthz?mode=test')
                .expect(400)
                .end(done);
        });

        it('should return 400 for request with body', function(done) {
            request(server)
                .get('/healthz')
                .send({ 'mode': 'test' })
                .expect(400)
                .end(done);
        });
    });

    // Method not allowed scenarios
    describe('Invalid HTTP Methods', function() {
        it('should return 405 for POST request', function(done) {
            request(server)
                .post('/healthz')
                .expect(405)
                .end(done);
        });

        it('should return 405 for PUT request', function(done) {
            request(server)
                .put('/healthz')
                .expect(405)
                .end(done);
        });

        it('should return 405 for DELETE request', function(done) {
            request(server)
                .delete('/healthz')
                .expect(405)
                .end(done);
        });

        it('should return 405 for PATCH request', function(done) {
            request(server)
                .patch('/healthz')
                .expect(405)
                .end(done);
        });
    });
});