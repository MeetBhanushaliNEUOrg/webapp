#!/bin/bash

# Create a new Linux group and user
echo "Creating application group and user..."
sudo groupadd -f $APP_USER_GROUP
sudo useradd -g $APP_USER_GROUP -s /usr/sbin/nologin $APP_USER_GROUP || echo "User already exists, skipping..."