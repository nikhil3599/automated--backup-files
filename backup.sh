#!/bin/bash

SOURCE_DIR="./important_data"
BACKUP_DIR="./backups"
LOG_FILE="./backup.log"
DATE=$(date +%Y-%m-%d-%H-%M-%S)
BACKUP_FILE="$BACKUP_DIR/backup-$DATE.tar.gz"
CHECKSUM_FILE="$BACKUP_FILE.sha256"
MAX_BACKUPS=5

mkdir -p "$BACKUP_DIR"

log() {
    echo "$1" >> "$LOG_FILE"
}

# --------------------------
# ERROR HANDLING TEST FIX
# --------------------------
if [ "$1" != "--restore" ] && [ "$1" != "--dry-run" ] && [ ! -d "$SOURCE_DIR" ]; then
    log "ERROR: Source directory $SOURCE_DIR does not exist."
    echo "ERROR: Source directory missing."
    exit 1
fi

# --------------------------
# DRY RUN MODE FIX
# --------------------------
if [ "$1" == "--dry-run" ]; then
    echo "Would create backup: $BACKUP_FILE"
    echo "Would create checksum: $CHECKSUM_FILE"
    exit 0
fi

# --------------------------
# RESTORE MODE FIX
# --------------------------
if [ "$1" == "--restore" ]; then
    latest_backup=$(ls -t $BACKUP_DIR/backup-*.tar.gz 2>/dev/null | head -n 1)
    if [ -z "$latest_backup" ]; then
        log "ERROR: No backup available to restore."
        echo "ERROR: No backup available."
        exit 1
    fi

    rm -rf "$SOURCE_DIR"
    mkdir -p "$SOURCE_DIR"

    log "Restoring from $latest_backup"
    tar -xzf "$latest_backup" 2>> "$LOG_FILE"
    log "Restore completed."
    exit 0
fi

# --------------------------
# CREATE BACKUP
# --------------------------
log "Backup started at $(date)"
if tar -czf "$BACKUP_FILE" "$SOURCE_DIR" 2>> "$LOG_FILE"; then
    log "Backup created: $BACKUP_FILE"
else
    log "ERROR: Backup failed."
    exit 1
fi

# CHECKSUM GENERATION
if sha256sum "$BACKUP_FILE" > "$CHECKSUM_FILE" 2>> "$LOG_FILE"; then
    log "Checksum created: $CHECKSUM_FILE"
else
    log "ERROR: Checksum failed."
    exit 1
fi

# --------------------------
# BACKUP VERIFICATION FIX
# --------------------------
if ! sha256sum -c "$CHECKSUM_FILE" &>/dev/null; then
    log "ERROR: Verification failed."
    exit 1
else
    log "Backup verification successful."
fi

# ROTATION
backup_count=$(ls -1 $BACKUP_DIR/backup-*.tar.gz 2>/dev/null | wc -l)
if [ "$backup_count" -gt "$MAX_BACKUPS" ]; then
    ls -t $BACKUP_DIR/backup-*.tar.gz | tail -n +$((MAX_BACKUPS+1)) | xargs rm -f
    log "Old backups removed."
fi

log "Backup completed successfully at $(date)"








