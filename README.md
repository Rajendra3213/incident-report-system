# 🚨 Ushahidi Protest Incident Reporting System

A comprehensive incident reporting platform designed for monitoring and managing protest-related events with real-time reporting, GPS tracking, and administrative oversight.

## 🚀 Quick Deployment

### Ubuntu Server (Production)
```bash
# Download and run the deployment script
wget https://raw.githubusercontent.com/your-repo/ubuntu-deploy.sh
sudo chmod +x ubuntu-deploy.sh
sudo ./ubuntu-deploy.sh
```

### Local Development
```bash
# Quick setup for testing
chmod +x quick-setup.sh
./quick-setup.sh
```

### Manual Setup
```bash
# Traditional Docker setup
chmod +x setup.sh
./setup.sh
```

## 📱 Access Points

| Interface | URL | Description |
|-----------|-----|-------------|
| **Incident Reporter** | `/incident-reporter.html` | Public incident submission |
| **Public Dashboard** | `/public-incidents.html` | Real-time incident feed |
| **Admin Panel** | `/admin-dashboard.html` | Management interface |
| **API Endpoint** | `/api/v3/posts` | REST API for integrations |

## ✨ Key Features

### 🎯 **Real-time Reporting**
- GPS location capture
- One-tap emergency buttons
- Category-based incident classification
- Mobile-responsive design

### 📊 **Public Dashboard**
- Live incident feed with auto-refresh
- Statistical overview (Total, Today, Last Hour)
- Advanced filtering by category
- Mobile-optimized interface

### 🛡️ **Admin Controls**
- Incident verification system
- Priority-based management
- Bulk operations
- Emergency alert broadcasting
- Data export capabilities

### 🔒 **Security Features**
- Rate limiting on API endpoints
- CSRF protection
- Secure password generation
- SSL/TLS ready configuration
- Firewall integration

## 📋 Incident Categories

| Category | Icon | Priority | Description |
|----------|------|----------|-------------|
| **Violence/Clashes** | 🔴 | High | Physical confrontations |
| **Arrests** | 🟣 | High | Detentions by authorities |
| **Injuries** | ❤️ | Critical | Medical emergencies |
| **Property Damage** | 🟠 | Medium | Vandalism/destruction |
| **Road Blockades** | 🔵 | Medium | Traffic disruptions |
| **Large Gatherings** | 👥 | Low | Crowd monitoring |

## 🔌 API Integration

### Submit Incident
```bash
POST /api/v3/posts
Content-Type: application/json

{
  "title": "Incident Title",
  "content": "Detailed description",
  "values": {
    "category": "violence",
    "location": {"lat": 27.7172, "lon": 85.3240}
  }
}
```

### Retrieve Reports
```bash
GET /api/v3/posts?category=violence&limit=50
```

## 🛠️ System Management

### Service Control
```bash
# Check status
sudo systemctl status ushahidi-incident-reporter

# Restart service
sudo systemctl restart ushahidi-incident-reporter

# View logs
cd /opt/ushahidi-incident-reporter
docker-compose logs -f
```

### Backup & Recovery
```bash
# Manual backup
/opt/ushahidi-incident-reporter/backup.sh

# Restore from backup
docker-compose exec mysql mysql -u root -p ushahidi < backup.sql
```

## 🔐 Security Configuration

### SSL Setup
```bash
# Install SSL certificate
sudo certbot --nginx -d yourdomain.com

# Auto-renewal
sudo crontab -e
# Add: 0 12 * * * /usr/bin/certbot renew --quiet
```

### Firewall Rules
```bash
# Basic protection
sudo ufw enable
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

## 📊 Monitoring & Alerts

### Health Checks
- **API Health**: `GET /api/config`
- **Database**: Connection monitoring
- **Storage**: Disk space alerts
- **Performance**: Response time tracking

### Log Locations
- **Application**: `/opt/ushahidi-incident-reporter/`
- **Nginx**: `/var/log/nginx/`
- **System**: `/var/log/syslog`

## 🚀 Production Deployment Checklist

- [ ] Run Ubuntu deployment script
- [ ] Configure SSL certificates
- [ ] Set up monitoring
- [ ] Configure backups
- [ ] Test incident reporting flow
- [ ] Verify admin panel access
- [ ] Set up alerting
- [ ] Document access credentials

## 🆘 Troubleshooting

### Common Issues

**Services won't start:**
```bash
docker-compose down
docker-compose up -d
docker-compose logs
```

**Database connection errors:**
```bash
# Check MySQL status
docker-compose exec mysql mysql -u root -p -e "SHOW DATABASES;"
```

**Permission issues:**
```bash
sudo chown -R 1000:1000 /opt/ushahidi-incident-reporter/storage
sudo chmod -R 755 /opt/ushahidi-incident-reporter/storage
```

## 📞 Support

For technical support and deployment assistance:
- Check logs: `docker-compose logs`
- Review configuration: `/opt/ushahidi-incident-reporter/.env`
- Monitor resources: `docker stats`

---

**⚠️ Important**: This system is designed for emergency incident reporting. Ensure proper security measures and regular backups in production environments.