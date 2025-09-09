#!/bin/bash

# Quick Setup Script for Development/Testing
echo "🚀 Quick Setup for Ushahidi Incident Reporting (Development Mode)"

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker not found. Please install Docker first."
    echo "Visit: https://docs.docker.com/get-docker/"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose not found. Please install Docker Compose first."
    exit 1
fi

# Create environment file with default values
if [ ! -f .env ]; then
    echo "📝 Creating environment file..."
    cp .env.example .env
    
    # Generate secure passwords
    DB_PASS=$(openssl rand -base64 16 2>/dev/null || date +%s | sha256sum | base64 | head -c 16)
    ROOT_PASS=$(openssl rand -base64 16 2>/dev/null || date +%s | sha256sum | base64 | head -c 16)
    APP_KEY=$(openssl rand -base64 32 2>/dev/null || date +%s | sha256sum | base64 | head -c 32)
    
    sed -i "s/your_secure_database_password_here/$DB_PASS/g" .env
    sed -i "s/your_secure_root_password_here/$ROOT_PASS/g" .env  
    sed -i "s/your_32_character_app_key_here/$APP_KEY/g" .env
fi

# Create directories
mkdir -p storage config ssl html

# Copy HTML files
cp *.html html/ 2>/dev/null || echo "⚠️  HTML files will be created by containers"

# Set permissions
chmod -R 755 storage config html

# Start services
echo "🐳 Starting services..."
docker-compose up -d

# Wait for services
echo "⏳ Waiting for services..."
sleep 30

# Health check
if curl -f http://localhost >/dev/null 2>&1; then
    echo "✅ Services started successfully!"
else
    echo "⚠️  Services may still be starting. Check with: docker-compose logs"
fi

echo ""
echo "🎉 Quick setup completed!"
echo ""
echo "📊 Access URLs:"
echo "  • Main: http://localhost"
echo "  • Reporter: http://localhost/incident-reporter.html"
echo "  • Public View: http://localhost/public-incidents.html"
echo "  • Admin: http://localhost/admin-dashboard.html"
echo ""
echo "🔧 Management:"
echo "  • Logs: docker-compose logs"
echo "  • Stop: docker-compose down"
echo "  • Restart: docker-compose restart"
echo ""