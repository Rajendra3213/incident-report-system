#!/bin/bash
set -e

# Ubuntu Server Deployment Script for Ushahidi Incident Reporting
# Usage: sudo ./ubuntu-deploy.sh

echo "🚀 Starting Ushahidi Incident Reporting System Deployment..."

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run as root: sudo ./ubuntu-deploy.sh"
    exit 1
fi

# Update system
echo "📦 Updating system packages..."
apt update && apt upgrade -y

# Install required packages
echo "🔧 Installing Docker, Docker Compose, and dependencies..."
apt install -y curl wget git nginx certbot python3-certbot-nginx ufw

# Install Docker
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
fi

# Install Docker Compose
if ! command -v docker-compose &> /dev/null; then
    curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
fi

# Create deployment directory
DEPLOY_DIR="/opt/ushahidi-incident-reporter"
mkdir -p $DEPLOY_DIR
cd $DEPLOY_DIR

# Generate secure passwords
DB_PASSWORD=$(openssl rand -base64 32)
ROOT_PASSWORD=$(openssl rand -base64 32)
APP_KEY=$(openssl rand -base64 32)

# Create environment file
cat > .env << EOF
DB_PASSWORD=$DB_PASSWORD
ROOT_PASSWORD=$ROOT_PASSWORD
APP_KEY=$APP_KEY
DOMAIN=localhost
EOF

# Create secure docker-compose.yml
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  ushahidi:
    image: ushahidi/platform:latest
    environment:
      - DB_HOST=mysql
      - DB_DATABASE=ushahidi
      - DB_USERNAME=ushahidi
      - DB_PASSWORD=${DB_PASSWORD}
      - APP_KEY=base64:${APP_KEY}
      - CACHE_DRIVER=redis
      - QUEUE_DRIVER=redis
      - REDIS_HOST=redis
    depends_on:
      - mysql
      - redis
    volumes:
      - ./storage:/var/www/storage
      - ./config:/var/www/config
    restart: unless-stopped

  mysql:
    image: mysql:8.0
    environment:
      - MYSQL_ROOT_PASSWORD=${ROOT_PASSWORD}
      - MYSQL_DATABASE=ushahidi
      - MYSQL_USER=ushahidi
      - MYSQL_PASSWORD=${DB_PASSWORD}
    volumes:
      - mysql_data:/var/lib/mysql
    restart: unless-stopped

  redis:
    image: redis:alpine
    restart: unless-stopped

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
      - ./html:/usr/share/nginx/html:ro
    depends_on:
      - ushahidi
    restart: unless-stopped

volumes:
  mysql_data:
EOF

# Create nginx configuration
cat > nginx.conf << 'EOF'
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    
    upstream ushahidi {
        server ushahidi:80;
    }

    # Rate limiting
    limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
    limit_req_zone $binary_remote_addr zone=general:10m rate=30r/s;

    server {
        listen 80;
        server_name _;
        
        client_max_body_size 100M;
        
        # Security headers
        add_header X-Frame-Options DENY;
        add_header X-Content-Type-Options nosniff;
        add_header X-XSS-Protection "1; mode=block";
        add_header Referrer-Policy strict-origin-when-cross-origin;

        # Serve static files
        location / {
            try_files $uri $uri/ @ushahidi;
            root /usr/share/nginx/html;
            index incident-reporter.html;
        }

        # API endpoints with rate limiting
        location /api/ {
            limit_req zone=api burst=20 nodelay;
            proxy_pass http://ushahidi;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            
            # CORS headers
            add_header Access-Control-Allow-Origin *;
            add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS";
            add_header Access-Control-Allow-Headers "Authorization, Content-Type, X-CSRF-Token";
        }

        # Proxy to Ushahidi
        location @ushahidi {
            limit_req zone=general burst=50 nodelay;
            proxy_pass http://ushahidi;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
    }
}
EOF

# Create directories
mkdir -p storage config ssl html

# Copy HTML files to nginx directory
cp /home/*/Desktop/Nepal-rescue-mission/App2/*.html html/ 2>/dev/null || {
    echo "⚠️  HTML files not found in expected location. Creating basic files..."
    
    # Create basic incident reporter
    cat > html/incident-reporter.html << 'HTMLEOF'
<!DOCTYPE html>
<html><head><title>Incident Reporter</title></head>
<body><h1>Incident Reporter</h1><p>System is being configured...</p></body></html>
HTMLEOF

    cat > html/index.html << 'HTMLEOF'
<!DOCTYPE html>
<html><head><title>Ushahidi Incident Reporting</title></head>
<body><h1>Welcome to Incident Reporting System</h1><a href="incident-reporter.html">Report Incident</a></body></html>
HTMLEOF
}

# Set permissions
chown -R 1000:1000 storage config
chmod -R 755 storage config html

# Configure firewall
echo "🔒 Configuring firewall..."
ufw --force enable
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp

# Start services
echo "🐳 Starting Docker services..."
docker-compose up -d

# Wait for services with proper health check
echo "⏳ Waiting for services to be ready..."
for i in {1..30}; do
    if curl -f http://localhost/api/config >/dev/null 2>&1; then
        echo "✅ Services are ready!"
        break
    fi
    echo "Waiting... ($i/30)"
    sleep 10
done

# Create systemd service for auto-start
cat > /etc/systemd/system/ushahidi-incident-reporter.service << 'EOF'
[Unit]
Description=Ushahidi Incident Reporter
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/ushahidi-incident-reporter
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF

systemctl enable ushahidi-incident-reporter.service

# Create backup script
cat > /opt/ushahidi-incident-reporter/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/opt/backups/ushahidi"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p $BACKUP_DIR

# Backup database
docker-compose exec -T mysql mysqldump -u root -p$ROOT_PASSWORD ushahidi > $BACKUP_DIR/db_$DATE.sql

# Backup files
tar -czf $BACKUP_DIR/files_$DATE.tar.gz storage config

# Keep only last 7 days of backups
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup completed: $DATE"
EOF

chmod +x /opt/ushahidi-incident-reporter/backup.sh

# Add daily backup cron job
echo "0 2 * * * root /opt/ushahidi-incident-reporter/backup.sh" >> /etc/crontab

# Display deployment information
echo ""
echo "🎉 Deployment completed successfully!"
echo ""
echo "📊 Access Information:"
echo "  • Main Site: http://$(hostname -I | awk '{print $1}')"
echo "  • Incident Reporter: http://$(hostname -I | awk '{print $1}')/incident-reporter.html"
echo "  • Admin Panel: http://$(hostname -I | awk '{print $1}')/admin-dashboard.html"
echo "  • API: http://$(hostname -I | awk '{print $1}')/api"
echo ""
echo "🔐 Security Information:"
echo "  • Database Password: $DB_PASSWORD"
echo "  • Root Password: $ROOT_PASSWORD"
echo "  • App Key: $APP_KEY"
echo "  • Credentials saved in: /opt/ushahidi-incident-reporter/.env"
echo ""
echo "🛠️ Management Commands:"
echo "  • View logs: cd /opt/ushahidi-incident-reporter && docker-compose logs"
echo "  • Restart: systemctl restart ushahidi-incident-reporter"
echo "  • Backup: /opt/ushahidi-incident-reporter/backup.sh"
echo ""
echo "⚠️  Next Steps:"
echo "  1. Configure SSL: certbot --nginx -d yourdomain.com"
echo "  2. Update firewall rules as needed"
echo "  3. Set up monitoring and alerting"
echo "  4. Configure regular backups"
echo ""
echo "📝 Log files location: /opt/ushahidi-incident-reporter/"
echo ""
EOF