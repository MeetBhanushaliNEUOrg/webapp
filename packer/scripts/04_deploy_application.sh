#!/bin/bash

# Static configs
REMOTE_APP_DIR="/opt/csye6225"

# Move and unzip application
echo "Setting up application directory..."

# Create directory and deploy application
sudo mkdir -p $REMOTE_APP_DIR/webapp
cd $REMOTE_APP_DIR/webapp
sudo unzip -o /tmp/webapp.zip

# Set appropriate permissions
sudo chown -R $APP_USER_GROUP: $REMOTE_APP_DIR
# sudo chmod -R 755 $REMOTE_APP_DIR

# Install node modules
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

#GCP changes
 
# Verify they are enabled
sudo systemctl is-enabled postgresql
sudo systemctl is-enabled csye6225.service
 
# Create startup verification script
sudo tee /opt/app/webapp/startup-check.sh << 'EOL'
#!/bin/bash
# Wait for PostgreSQL to be ready
timeout 60 bash -c 'until pg_isready; do sleep 1; done'
# Start our service
sudo systemctl start csye6225.service
EOL
 
sudo chmod +x /opt/app/webapp/startup-check.sh
 
# Add to startup
sudo tee /etc/systemd/system/startup-check.service << 'EOL'
[Unit]
Description=Startup Check Service
After=postgresql.service
Wants=postgresql.service
 
[Service]
Type=oneshot
ExecStart=/opt/app/webapp/startup-check.sh
RemainAfterExit=yes
 
[Install]
WantedBy=multi-user.target
EOL
 
sudo systemctl enable startup-check.service
 
#GCP verification
sudo systemctl status csye6225.service

# Create log directory
sudo mkdir -p /var/log/webapp
sudo chown -R csye6225:csye6225 /var/log/webapp

echo "Application deployment complete!"
