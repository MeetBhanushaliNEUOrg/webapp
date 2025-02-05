#!/bin/bash

# Static configs
REMOTE_APP_DIR="/opt/csye6225"
TEMP_APP_DIR="/tmp/webapp"
APP_GROUP=webapp
APP_USER=webapp

# Update system packages
echo "Updating system packages..."
sudo apt update -y
sudo apt upgrade -y

# Install PostgreSQL
echo "Installing PostgreSQL..."
sudo apt install postgresql postgresql-contrib -y

# Start and enable PostgreSQL service
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Load database credentials from the .env file on the remote server
source $TEMP_APP_DIR/.env

# Check if database exists
DB_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'" | grep -q 1; echo $?)

if [ "$DB_EXISTS" -ne 0 ]; then
    echo "Database does not exist. Creating database..."
    # Create database
    sudo -u postgres psql -c "CREATE DATABASE \"$DB_NAME\";"
    # Create user if not exists
    sudo -u postgres psql -c "DO \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_user WHERE usename = '$DB_USERNAME') THEN
            CREATE USER \"$DB_USERNAME\" WITH PASSWORD '$DB_PASSWORD';
        END IF;
    END
    \$\$;"
    # Grant privileges
    sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE \"$DB_NAME\" TO \"$DB_USERNAME\";"
    # Grant schema privileges
    sudo -u postgres psql -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO \"$DB_USERNAME\";"
else
    echo "Database already exists. Skipping database creation..."
fi

# Create a new Linux group and user
echo "Creating application group and user..."
sudo groupadd -f $APP_GROUP
sudo useradd -m -g $APP_GROUP -s /bin/bash $APP_USER || echo "User already exists, skipping..."

# Move and unzip application on the remote server
echo "Setting up application directory..."

# Unzip and change user, group, permissions
apt install -y unzip
mkdir -p $REMOTE_APP_DIR
cd $REMOTE_APP_DIR
unzip -o $TEMP_APP_DIR/webapp.zip
sudo chown -R $APP_USER: $REMOTE_APP_DIR
sudo chmod -R 750 $REMOTE_APP_DIR

echo "Setup complete!"
