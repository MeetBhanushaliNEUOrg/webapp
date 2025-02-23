#!/bin/bash

# Static configs
REMOTE_APP_DIR="/opt/csye6225"

# Move and unzip application
echo "Setting up application directory..."

# Create directory and deploy application
sudo mkdir -p $REMOTE_APP_DIR
cd $REMOTE_APP_DIR
sudo unzip -o /tmp/webapp.zip

# Set appropriate permissions
sudo chown -R $APP_USER_GROUP: $REMOTE_APP_DIR
# sudo chmod -R 755 $REMOTE_APP_DIR

# Install node modules
cd webapp
sudo npm i --no-progress

# Create env file
sudo -E bash -c 'cat << "EOF" > .env
DB_NAME='$DB_NAME'
DB_USERNAME='$DB_USERNAME'
DB_PASSWORD='$DB_PASSWORD'
DB_HOST='$DB_HOST'
DB_PORT='$DB_PORT'
PORT='$PORT'
NODE_ENV='$NODE_ENV'
EOF'

# Copy the service
sudo cp /tmp/systemd.service /etc/systemd/system/csye6225.service
sudo rm /tmp/systemd.service

# Reload systemd and enable service
sudo systemctl daemon-reload
sudo systemctl enable csye6225.service

echo "Application deployment complete!"
