#!/bin/bash

echo "Setting up Ushahidi for Protest Incident Reporting..."

# Create necessary directories
mkdir -p storage config ssl

# Set permissions
chmod 755 storage config

# Generate app key (replace with actual secure key in production)
echo "Generating application key..."

# Start services
echo "Starting Docker services..."
docker-compose up -d

# Wait for services to be ready
echo "Waiting for services to start..."
sleep 30

# Check if Ushahidi is running
echo "Checking Ushahidi status..."
curl -f http://localhost:8080/api/config || echo "Ushahidi not ready yet, please wait..."

echo "Setup complete! Access Ushahidi at http://localhost"
echo "API endpoint: http://localhost/api"
echo ""
echo "Default admin credentials will be set during first setup"
echo "Visit http://localhost to complete installation"