#!/bin/bash

# Update system packages
echo "Updating system packages..."
sudo apt update -y
sudo apt upgrade -y

# Install required packages
echo "Installing required packages..."
sudo apt install postgresql postgresql-contrib -y
sudo apt install unzip -y
sudo apt install -y nodejs
sudo apt install -y npm

# Start and enable PostgreSQL service
sudo systemctl start postgresql
sudo systemctl enable postgresql

echo "All packages installed successfully!"
