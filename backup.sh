#!/bin/bash

# Directory to back up (change if needed)
SOURCE_DIR="/home/sai_nikhil"

# Backup and log directories
BACKUP_DIR="/home/sai_nikhil/backup-system/backups"
LOG_FILE="/home/sai_nikhil/backup-system/logs/backup.log"

echo "Backing up: $SOURCE_DIR"
echo "Backup started at $(date)" >> "$LOG_FILE"

# Create the backup
tar -czf "$BACKUP_DIR/backup_$(date +%F_%H-%M-%S).tar.gz" "$SOURCE_DIR"

echo "Backup completed at $(date)" >> "$LOG_FILE"

# Keep only the last 7 days of backups
find "$BACKUP_DIR" -type f -mtime +7 -name "backup_*.tar.gz" -exec rm {} \;

echo "Cleanup done at $(date) (kept last 7 days)" >> "$LOG_FILE"




