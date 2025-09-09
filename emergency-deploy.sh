#!/bin/bash

echo "🚨 EMERGENCY DEPLOYMENT - Ushahidi Incident Reporting"

# Install Docker if not present
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
fi

# Install Docker Compose if not present
if ! command -v docker-compose &> /dev/null; then
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi

# Create directories
mkdir -p storage config ssl

# Set permissions
chmod 755 storage config

# Start services immediately
docker-compose up -d

echo "✅ EMERGENCY SYSTEM DEPLOYED!"
echo ""
echo "🌐 ACCESS URLS:"
echo "  • Incident Reporter: http://localhost/incident-reporter.html"
echo "  • Public Dashboard: http://localhost/public-incidents.html" 
echo "  • Admin Panel: http://localhost/admin-dashboard.html"
echo "  • API: http://localhost/api"
echo ""
echo "🔑 HARDCODED CREDENTIALS:"
echo "  • Database: ushahidi/ushahidi123"
echo "  • Root: root123"
echo "  • App Key: emergency-key-2024-ushahidi-protest"
echo ""
echo "⚡ SYSTEM IS LIVE AND READY FOR INCIDENT REPORTING!"