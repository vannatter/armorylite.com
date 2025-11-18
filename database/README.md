# Database Documentation

This directory contains database schemas, migrations, and seed data for Armory Lite.

## Directory Structure

```
database/
├── schema.sql          # Full database schema
├── migrations/         # Database migrations
├── seeds/              # Seed data for development
└── README.md          # This file
```

## Database Schema

The Armory Lite database stores World of Warcraft character data, items, achievements, and other game information retrieved from the Battle.net API.

### Main Tables

- **characters** - Character profile data
- **items** - Item information and stats
- **talents** - Talent and specialization data
- **achievements** - Achievement tracking
- **guilds** - Guild information
- **servers** - Realm/server data
- **classes** - Character class definitions
- **races** - Character race definitions
- **professions** - Profession information
- **enchants** - Enchantment data
- **gems** - Gem and socket information

## Setup

### Initial Setup

1. Create the database:
```sql
CREATE DATABASE armorylite CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

2. Import the schema:
```bash
mysql -u username -p armorylite < schema.sql
```

### Using Docker

If using Docker Compose, the schema is automatically imported on first run:

```bash
docker-compose up -d
```

The schema file is mounted to `/docker-entrypoint-initdb.d/01-schema.sql` in the MySQL container.

## Migrations

Database migrations should be placed in the `migrations/` directory and named with a timestamp:

```
migrations/
├── 20240101_000000_create_characters_table.sql
├── 20240101_000001_add_achievements_table.sql
└── 20240101_000002_update_items_schema.sql
```

### Running Migrations

```bash
# Manual migration
mysql -u username -p armorylite < migrations/20240101_000000_create_characters_table.sql

# Or use CakePHP schema tool
./cake/console/cake schema update
```

## Seed Data

Development seed data can be added to the `seeds/` directory:

```
seeds/
├── classes.sql      # WoW class data
├── races.sql        # WoW race data
├── servers.sql      # Server/realm data
└── test_data.sql    # Test character data
```

### Loading Seed Data

```bash
mysql -u username -p armorylite < seeds/classes.sql
mysql -u username -p armorylite < seeds/races.sql
```

## Backup and Restore

### Creating Backups

```bash
# Full database backup
mysqldump -u username -p armorylite > backup_$(date +%Y%m%d).sql

# Schema only (no data)
mysqldump -u username -p --no-data armorylite > schema.sql

# Data only (no structure)
mysqldump -u username -p --no-create-info armorylite > data.sql
```

### Restoring from Backup

```bash
mysql -u username -p armorylite < backup_20240101.sql
```

## Character Encoding

All tables use UTF-8 encoding (utf8mb4) to properly support character names with special characters, including those from non-English realms.

```sql
ALTER DATABASE armorylite CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE characters CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## Indexes

Ensure proper indexes are in place for optimal query performance:

```sql
-- Example indexes
CREATE INDEX idx_character_name ON characters(name);
CREATE INDEX idx_character_realm ON characters(realm);
CREATE INDEX idx_character_updated ON characters(updated_at);
CREATE INDEX idx_guild_name ON guilds(name, realm);
```

## Maintenance

### Optimize Tables

```sql
OPTIMIZE TABLE characters, items, achievements, guilds;
```

### Analyze Tables

```sql
ANALYZE TABLE characters, items, achievements, guilds;
```

### Check Table Integrity

```sql
CHECK TABLE characters;
REPAIR TABLE characters;
```

## Cache Considerations

Character data is cached to reduce API calls to Battle.net:

- Character profiles: Cached for 30 minutes
- Guild rosters: Cached for 1 hour
- Item data: Cached for 24 hours
- Achievement data: Cached for 24 hours

Cached data is stored in the `app/tmp/cache/` directory, not in the database.

## Notes

- Always backup the database before running migrations
- Test migrations on a development database first
- Keep the schema.sql file up to date with the current database structure
- Document any schema changes in migration files
- Use transactions for complex migrations

## References

- [MySQL Documentation](https://dev.mysql.com/doc/)
- [CakePHP Schema Management](https://book.cakephp.org/1.3/en/view/1564/Schema-management-and-migrations)
- [Battle.net API Documentation](https://develop.battle.net/documentation/world-of-warcraft)
