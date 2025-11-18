# Armory Lite

A World of Warcraft character profile viewer built with CakePHP, providing an alternative interface to Blizzard's Armory.

## Features

- Character profile viewing with gear, talents, achievements, and statistics
- Support for multiple WoW regions (US, EU, KR, TW, CN)
- Guild roster browsing
- Character search functionality
- Real-time data from Battle.net API
- Responsive character display with 3D model rendering

## Technology Stack

- **Backend**: PHP 5.6+ with CakePHP 1.3.11
- **Database**: MySQL 5.7+
- **Frontend**: jQuery, HTML5, CSS3
- **External APIs**: Battle.net API, WoWHead tooltips

## Quick Start

### Prerequisites

- PHP 5.6+ (PHP 7.4 recommended)
- MySQL 5.7+ or MariaDB 10.3+
- Apache with mod_rewrite enabled
- Composer (for dependency management)
- Battle.net API key ([Get one here](https://develop.battle.net/))

### Installation Options

#### Option 1: Docker (Recommended)

```bash
# Clone the repository
git clone <repository-url>
cd armorylite.com

# Copy environment file
cp .env.example .env

# Edit .env with your configuration
nano .env

# Start with Docker Compose
docker-compose up -d

# Run database migrations
docker-compose exec app ./setup.sh
```

Visit `http://localhost:8080`

#### Option 2: Traditional Setup

See [INSTALL.md](INSTALL.md) for detailed manual installation instructions.

### Quick Configuration

1. **Database Configuration**
   ```bash
   cp app/config/database.php-default app/config/database.php
   # Edit database.php with your MySQL credentials
   ```

2. **Application Configuration**
   ```bash
   cp app/config/config.php-default app/config/config.php
   # Edit config.php with your Battle.net API key
   ```

3. **Set Permissions**
   ```bash
   chmod -R 777 app/tmp/
   ```

4. **Import Database Schema**
   ```bash
   mysql -u root -p armorylite < database/schema.sql
   ```

## Configuration

### Environment Variables

Create a `.env` file in the root directory:

```env
# Database
DB_HOST=localhost
DB_USER=your_database_user
DB_PASS=your_database_password
DB_NAME=armorylite

# Battle.net API
BATTLENET_API_KEY=your_api_key_here

# Site Settings
SITE_MODE=1
SITE_URL=http://localhost
DEBUG_MODE=0

# Icon Storage
ICON_PATH=/path/to/armorylite.com/app/webroot/img/icons/
ICON_WEB_PATH=/img/icons/
```

### Battle.net API Key

1. Visit [Battle.net Developer Portal](https://develop.battle.net/)
2. Create a new application
3. Copy your Client ID and Client Secret
4. Add them to your configuration

## Development

### Project Structure

```
armorylite.com/
├── app/                    # Application code
│   ├── controllers/        # Request handlers
│   ├── models/            # Database models
│   ├── views/             # Templates
│   ├── webroot/           # Public files (CSS, JS, images)
│   └── config/            # Configuration files
├── cake/                  # CakePHP framework core
├── database/              # SQL schemas and migrations
├── docker/                # Docker configuration
└── vendors/               # Third-party libraries
```

### Running Tests

```bash
# Unit tests
./cake/console/cake testsuite app all

# With Docker
docker-compose exec app ./cake/console/cake testsuite app all
```

### Code Style

This project follows CakePHP 1.3 conventions:
- Controller classes end with `Controller`
- Model classes are singular
- View files use `.ctp` extension

## Deployment

### Production Checklist

- [ ] Set `SITE_MODE=1` (production)
- [ ] Set `DEBUG_MODE=0`
- [ ] Generate new security salt in `app/config/core.php`
- [ ] Enable HTTPS
- [ ] Configure proper file permissions (remove 777)
- [ ] Set up cron jobs for cache clearing
- [ ] Enable gzip compression
- [ ] Configure CDN for static assets
- [ ] Set up monitoring and logging

### Security Considerations

1. **Never commit sensitive data** - Use environment variables
2. **Regenerate security salt** - Don't use the default
3. **Keep API keys secure** - Never expose in client-side code
4. **Update dependencies** - Check for security patches regularly
5. **Use HTTPS** - Especially for API communications

## API Integration

### Battle.net API Endpoints

The application uses the following Battle.net API endpoints:

- Character Profile: `/wow/character/{realm}/{characterName}`
- Guild Roster: `/wow/guild/{realm}/{guildName}`
- Item Data: `/wow/item/{itemId}`
- Achievement Data: `/wow/achievement/{achievementId}`

See [Battle.net API Documentation](https://develop.battle.net/documentation/world-of-warcraft) for more details.

## Troubleshooting

### Common Issues

**Character not found**
- Verify the character name and realm are correct
- Check that the Battle.net API key is valid
- Ensure the character is not too low level (may not appear in API)

**API rate limiting**
- Battle.net API has rate limits
- Implement caching to reduce API calls
- Consider upgrading your API tier

**Database connection errors**
- Check MySQL is running: `systemctl status mysql`
- Verify credentials in `app/config/database.php`
- Ensure database exists: `mysql -u root -p -e "SHOW DATABASES;"`

**Permission errors**
- `app/tmp/` directories need write permissions
- Check Apache user has access: `chown -R www-data:www-data app/tmp/`

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## License

This project is open source. Please check with the repository owner for licensing terms.

## Support

For issues and questions:
- Open an issue on GitHub
- Check existing documentation
- Review Battle.net API documentation

## Roadmap

### Planned Improvements

- [ ] Migrate to modern PHP framework (Laravel/CakePHP 5)
- [ ] Update to PHP 8.2+
- [ ] Modern frontend (Vue.js/React)
- [ ] RESTful API architecture
- [ ] Automated testing suite
- [ ] CI/CD pipeline
- [ ] Docker production deployment
- [ ] Redis caching layer
- [ ] WebSocket support for real-time updates

## Acknowledgments

- Blizzard Entertainment for Battle.net API
- WoWHead for tooltip integration
- CakePHP framework community

---

**Note**: This is a legacy application running on CakePHP 1.3.11. Consider migrating to a modern framework for long-term maintenance and security.
