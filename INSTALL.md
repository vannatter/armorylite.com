# Armory Lite - Detailed Installation Guide

This guide provides comprehensive instructions for installing and configuring Armory Lite.

## Table of Contents

1. [System Requirements](#system-requirements)
2. [Quick Start (Docker)](#quick-start-docker)
3. [Traditional Installation](#traditional-installation)
4. [Configuration](#configuration)
5. [Database Setup](#database-setup)
6. [Web Server Configuration](#web-server-configuration)
7. [Troubleshooting](#troubleshooting)
8. [Production Deployment](#production-deployment)

## System Requirements

### Minimum Requirements

- **PHP**: 5.6 or higher (7.4 recommended)
- **MySQL**: 5.7+ or MariaDB 10.3+
- **Apache**: 2.4+ with mod_rewrite enabled
- **Memory**: 512MB RAM minimum
- **Disk Space**: 500MB free space

### Required PHP Extensions

- curl
- json
- mbstring
- pdo
- pdo_mysql
- gd
- zlib

### Optional But Recommended

- **Redis**: For improved caching
- **Composer**: For dependency management
- **Node.js**: For frontend build tools
- **Git**: For version control

## Quick Start (Docker)

The fastest way to get Armory Lite running is with Docker.

### Step 1: Clone Repository

```bash
git clone <repository-url>
cd armorylite.com
```

### Step 2: Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit with your settings
nano .env
```

**Required Settings in .env:**

```env
BATTLENET_API_KEY=your_api_key_here
DB_NAME=armorylite
DB_USER=armorylite_user
DB_PASS=your_secure_password
```

### Step 3: Start Docker Containers

```bash
# Build and start containers
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f app
```

### Step 4: Import Database

```bash
# Access MySQL container
docker-compose exec db mysql -u root -p

# Create database and import schema
mysql> CREATE DATABASE IF NOT EXISTS armorylite CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
mysql> USE armorylite;
mysql> SOURCE /docker-entrypoint-initdb.d/01-schema.sql;
mysql> exit;
```

### Step 5: Access Application

Open your browser to: `http://localhost:8080`

**Additional Services:**
- phpMyAdmin: `http://localhost:8081`
- Redis: `localhost:6379`

## Traditional Installation

For servers without Docker, follow these steps for a traditional installation.

### Step 1: Install System Dependencies

#### Ubuntu/Debian

```bash
# Update package list
sudo apt update

# Install Apache, PHP, and MySQL
sudo apt install apache2 php php-cli php-curl php-json php-mbstring \
    php-mysql php-gd php-xml php-zip mysql-server git composer

# Enable Apache modules
sudo a2enmod rewrite headers expires deflate
sudo systemctl restart apache2
```

#### CentOS/RHEL

```bash
# Install Apache, PHP, and MySQL
sudo yum install httpd php php-cli php-curl php-json php-mbstring \
    php-mysqlnd php-gd php-xml mariadb-server git

# Start services
sudo systemctl start httpd
sudo systemctl start mariadb
sudo systemctl enable httpd
sudo systemctl enable mariadb
```

### Step 2: Clone Repository

```bash
# Navigate to web root
cd /var/www

# Clone repository
sudo git clone <repository-url> armorylite.com
cd armorylite.com

# Set ownership
sudo chown -R www-data:www-data /var/www/armorylite.com
```

### Step 3: Run Setup Script

```bash
# Make script executable
chmod +x setup.sh

# Run setup
./setup.sh
```

The setup script will:
- Check system requirements
- Create necessary directories
- Set proper permissions
- Copy configuration templates
- Install dependencies (if Composer is available)

### Step 4: Configure Database

#### Create Database

```bash
# Access MySQL
sudo mysql -u root -p

# Create database and user
CREATE DATABASE armorylite CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'armorylite_user'@'localhost' IDENTIFIED BY 'your_secure_password';
GRANT ALL PRIVILEGES ON armorylite.* TO 'armorylite_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

#### Import Database Schema

```bash
# Import schema (if available)
mysql -u armorylite_user -p armorylite < database/schema.sql
```

#### Configure Database Connection

Edit `app/config/database.php`:

```php
<?php
class DATABASE_CONFIG {
    var $default = array(
        'driver' => 'mysql',
        'persistent' => false,
        'host' => 'localhost',
        'login' => 'armorylite_user',
        'password' => 'your_secure_password',
        'database' => 'armorylite',
        'prefix' => '',
        'encoding' => 'utf8mb4',
    );
}
?>
```

### Step 5: Configure Application

Edit `app/config/config.php`:

```php
<?php
$config['Settings'] = array(
    'site_mode' => 2,  // 1 = production, 2 = development
    'site_url' => 'http://yourdomain.com',
    'Email' => array(
        'noreply' => 'noreply@yourdomain.com'
    ),
    'API' => array(
        'web' => 'YOUR_BATTLENET_API_KEY_HERE'
    ),
    'icon_path' => '/var/www/armorylite.com/app/webroot/img/icons/',
    'icon_web_path' => '/img/icons/'
);
?>
```

### Step 6: Set Permissions

```bash
# Set ownership
sudo chown -R www-data:www-data /var/www/armorylite.com

# Set permissions for temporary directories
sudo chmod -R 755 /var/www/armorylite.com/app/tmp
sudo chmod -R 755 /var/www/armorylite.com/app/webroot/img/icons

# Ensure web server can write to these directories
sudo chown -R www-data:www-data /var/www/armorylite.com/app/tmp
sudo chown -R www-data:www-data /var/www/armorylite.com/app/webroot/img/icons
```

## Configuration

### Battle.net API Setup

1. Visit the [Battle.net Developer Portal](https://develop.battle.net/)
2. Sign in with your Battle.net account
3. Click "Create Client"
4. Fill in application details:
   - **Client Name**: Armory Lite
   - **Redirect URIs**: Your site URL
   - **Service URL**: Your site URL
5. Copy your **Client ID** and **Client Secret**
6. Add to `app/config/config.php`:

```php
'API' => array(
    'web' => 'YOUR_CLIENT_ID_HERE'
),
```

### Environment Variables (.env)

For better security, use environment variables:

```env
# Database
DB_HOST=localhost
DB_NAME=armorylite
DB_USER=armorylite_user
DB_PASS=your_secure_password

# Battle.net API
BATTLENET_API_KEY=your_api_key
BATTLENET_CLIENT_ID=your_client_id
BATTLENET_CLIENT_SECRET=your_client_secret

# Site Settings
SITE_MODE=1
SITE_URL=https://yourdomain.com
DEBUG_MODE=0
```

### PHP Configuration

Recommended `php.ini` settings:

```ini
memory_limit = 256M
max_execution_time = 300
upload_max_filesize = 10M
post_max_size = 10M
date.timezone = America/New_York
```

## Web Server Configuration

### Apache Virtual Host

Create `/etc/apache2/sites-available/armorylite.conf`:

```apache
<VirtualHost *:80>
    ServerName yourdomain.com
    ServerAlias www.yourdomain.com
    DocumentRoot /var/www/armorylite.com/app/webroot

    <Directory /var/www/armorylite.com/app/webroot>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/armorylite-error.log
    CustomLog ${APACHE_LOG_DIR}/armorylite-access.log combined
</VirtualHost>
```

Enable the site:

```bash
sudo a2ensite armorylite
sudo systemctl reload apache2
```

### SSL/HTTPS Configuration (Recommended)

Install Certbot for Let's Encrypt:

```bash
# Install Certbot
sudo apt install certbot python3-certbot-apache

# Obtain SSL certificate
sudo certbot --apache -d yourdomain.com -d www.yourdomain.com
```

## Database Setup

### Creating Tables

If you have a schema file:

```bash
mysql -u armorylite_user -p armorylite < database/schema.sql
```

### Database Migrations (if available)

```bash
# Run migrations
./cake/console/cake schema update
```

### Database Backup

Regular backups are recommended:

```bash
# Backup script
mysqldump -u armorylite_user -p armorylite > backup_$(date +%Y%m%d).sql

# Restore from backup
mysql -u armorylite_user -p armorylite < backup_20240101.sql
```

## Troubleshooting

### Character Data Not Loading

**Problem**: Characters are not appearing or showing errors

**Solutions**:
1. Verify Battle.net API key is correct
2. Check API rate limits
3. Clear cache: `rm -rf app/tmp/cache/*`
4. Check error logs: `app/tmp/logs/error.log`

### Database Connection Errors

**Problem**: "Could not connect to database" error

**Solutions**:
1. Verify MySQL is running: `sudo systemctl status mysql`
2. Check credentials in `app/config/database.php`
3. Ensure database exists: `mysql -u root -p -e "SHOW DATABASES;"`
4. Check MySQL error log: `/var/log/mysql/error.log`

### 404 Errors / Routing Issues

**Problem**: All pages show 404 errors

**Solutions**:
1. Ensure mod_rewrite is enabled: `sudo a2enmod rewrite`
2. Check `.htaccess` file exists in `app/webroot/`
3. Verify `AllowOverride All` in Apache config
4. Restart Apache: `sudo systemctl restart apache2`

### Permission Errors

**Problem**: Cannot write to cache or log files

**Solutions**:
```bash
# Fix permissions
sudo chown -R www-data:www-data app/tmp
sudo chmod -R 755 app/tmp

# Check SELinux (CentOS/RHEL)
sudo setsebool -P httpd_unified 1
```

### Performance Issues

**Solutions**:
1. Enable OpCache in PHP
2. Install and configure Redis for caching
3. Optimize MySQL with proper indexes
4. Enable gzip compression in Apache
5. Use a CDN for static assets

## Production Deployment

### Pre-Deployment Checklist

- [ ] Set `SITE_MODE=1` (production mode)
- [ ] Set `DEBUG_MODE=0` (disable debug)
- [ ] Generate new security salt in `app/config/core.php`
- [ ] Configure HTTPS/SSL
- [ ] Set up database backups
- [ ] Configure log rotation
- [ ] Set proper file permissions (no 777)
- [ ] Test Battle.net API connectivity
- [ ] Configure cron jobs for cache clearing
- [ ] Set up monitoring and alerting
- [ ] Review and secure `.env` file
- [ ] Configure firewall rules

### Security Hardening

1. **Disable Debug Mode**
```php
Configure::write('debug', 0);
```

2. **Generate New Security Salt**
```bash
# Generate random string
openssl rand -base64 32
```

Add to `app/config/core.php`:
```php
Configure::write('Security.salt', 'YOUR_RANDOM_STRING_HERE');
```

3. **Restrict File Permissions**
```bash
# Application files
sudo chmod -R 755 /var/www/armorylite.com
sudo chmod -R 750 app/config

# Writable directories only
sudo chmod -R 755 app/tmp
sudo chmod -R 755 app/webroot/img/icons
```

4. **Configure Firewall**
```bash
# Allow HTTP/HTTPS only
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

### Performance Optimization

1. **Enable OpCache**
```ini
[opcache]
opcache.enable=1
opcache.memory_consumption=128
opcache.max_accelerated_files=10000
opcache.revalidate_freq=2
```

2. **Configure Redis Cache**

Install Redis:
```bash
sudo apt install redis-server
sudo systemctl enable redis-server
```

Update configuration to use Redis for sessions.

3. **Enable Apache Compression**
```apache
<IfModule mod_deflate.c>
    AddOutputFilterByType DEFLATE text/html text/plain text/xml text/css text/javascript application/javascript
</IfModule>
```

### Monitoring

Set up monitoring for:
- Uptime
- Response times
- Error rates
- Database performance
- Disk usage
- API rate limits

Recommended tools:
- New Relic
- Datadog
- Prometheus + Grafana
- UptimeRobot

## Additional Resources

- [CakePHP 1.3 Documentation](https://book.cakephp.org/1.3/en/The-Manual/The-Manual.html)
- [Battle.net API Documentation](https://develop.battle.net/documentation/world-of-warcraft)
- [Apache mod_rewrite Guide](https://httpd.apache.org/docs/2.4/mod/mod_rewrite.html)

## Support

If you encounter issues not covered in this guide:

1. Check application logs: `app/tmp/logs/error.log`
2. Check Apache error logs: `/var/log/apache2/error.log`
3. Review PHP error logs
4. Verify Battle.net API status
5. Open an issue on GitHub with detailed error information

---

**Last Updated**: 2024
**Version**: 1.0
