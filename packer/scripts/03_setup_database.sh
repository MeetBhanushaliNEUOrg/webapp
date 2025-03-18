#!/bin/bash

# Start and enable PostgreSQL service
sudo systemctl start postgresql
sudo systemctl enable postgresql

### TODO: Remove this code after RDS works
# # Check if database exists
# DB_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'" | grep -q 1; echo $?)

# if [ "$DB_EXISTS" -ne 0 ]; then
#     echo "Database does not exist. Creating database..."
#     # Create database
#     sudo -u postgres psql -c "CREATE DATABASE \"$DB_NAME\";"
#     # Create user if not exists
#     sudo -u postgres psql -c "DO \$\$
#     BEGIN
#         IF NOT EXISTS (SELECT FROM pg_user WHERE usename = '$DB_USERNAME') THEN
#             CREATE USER \"$DB_USERNAME\" WITH PASSWORD '$DB_PASSWORD';
#         END IF;
#     END
#     \$\$;"
#     # Grant privileges
#     sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE \"$DB_NAME\" TO \"$DB_USERNAME\";"
#     # Grant schema privileges
#     sudo -u postgres psql -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO \"$DB_USERNAME\";"
# else
#     echo "Database already exists. Skipping database creation..."
# fi
