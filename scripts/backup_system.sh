#!/bin/bash

# Automated Backup System for FiveM Server
# Creates incremental backups of resources and database

WORKSPACE_DIR="/workspaces/fivem"
BACKUP_DIR="$WORKSPACE_DIR/backups"
DATE_STR=$(date '+%Y%m%d_%H%M%S')

# Create backup directory
mkdir -p "$BACKUP_DIR"

echo "🇵🇹 Starting automated backup process..."

# Backup resources
echo "📦 Backing up resources..."
tar -czf "$BACKUP_DIR/resources_$DATE_STR.tar.gz" -C "$WORKSPACE_DIR" resources/ --exclude="*.log"

# Backup configuration files
echo "⚙️ Backing up configuration..."
tar -czf "$BACKUP_DIR/config_$DATE_STR.tar.gz" -C "$WORKSPACE_DIR" server.cfg server-data/ fxserver/server.cfg

# Backup database (if available)
if command -v mysqldump &> /dev/null; then
    echo "🗄️ Backing up database..."
    mysqldump -h localhost -u root fivem > "$BACKUP_DIR/database_$DATE_STR.sql"
    gzip "$BACKUP_DIR/database_$DATE_STR.sql"
fi

# Clean old backups (keep last 7 days)
echo "🧹 Cleaning old backups..."
find "$BACKUP_DIR" -name "*.tar.gz" -mtime +7 -delete
find "$BACKUP_DIR" -name "*.sql.gz" -mtime +7 -delete

# Create backup report
BACKUP_SIZE=$(du -sh "$BACKUP_DIR" | cut -f1)
echo "✅ Backup completed successfully!"
echo "📊 Backup directory size: $BACKUP_SIZE"
echo "📅 Backup created: $DATE_STR"

# Log backup completion
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Backup completed: $DATE_STR | Size: $BACKUP_SIZE" >> "$WORKSPACE_DIR/backup.log"
