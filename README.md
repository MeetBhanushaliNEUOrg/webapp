# Health Check API

A simple health check API implementation using Node.js, Express, and PostgreSQL with Sequelize ORM.

## Setup Instructions

### Prerequisites
- Node.js (v14 or higher)
- PostgreSQL (v12 or higher)
- npm (Node Package Manager)

### Installation Steps

1. Clone the repository
```bash
git clone git@github.com:MeetBhanushaliNEUOrg/webapp.git
cd webapp
```

2. Install dependencies
```bash
npm install
```

3. Create PostgreSQL database
```sql
CREATE DATABASE healthcheck_db;
```

4. Create `.env` file in project root with following content:
```plaintext
DB_USERNAME=postgres
DB_PASSWORD=root
DB_NAME=healthcheck_db
DB_HOST=localhost
DB_PORT=5432
PORT=8080
```

5. Start the application
```bash
node src/app.js
```

## Test Cases

### 1. Record Insertion Test
- Expected: HTTP 200 OK when record is inserted successfully
```bash
curl -v http://localhost:8080/healthz
```
- Expected: HTTP 503 Service Unavailable when insert fails
(Test by stopping database server)

### 2. Cache Control Header Test
```bash
curl -v http://localhost:8080/healthz
```
Verify response includes:
```
Cache-Control: no-cache, no-store, must-revalidate
```

### 3. Payload Validation Test
```bash
curl -v -X GET -d "data" http://localhost:8080/healthz
```
Expected: HTTP 400 Bad Request

### 4. Empty Response Test
```bash
curl -v http://localhost:8080/healthz
```
Expected: Response body should be empty

### 5. Method Not Allowed Test
```bash
curl -v -X POST http://localhost:8080/healthz
curl -v -X PUT http://localhost:8080/healthz
curl -v -X DELETE http://localhost:8080/healthz
curl -v -X PATCH http://localhost:8080/healthz
```
Expected: HTTP 405 Method Not Allowed for all non-GET requests

## Updating readme for ass 06 demo