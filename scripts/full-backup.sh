#!/bin/bash
# Full system backup orchestrator
set -euo pipefail
LOG="/var/log/backup/full-backup-$(date +%Y%m%d).log"
BACKUP_BASE="/backup"
mkdir -p "$(dirname "$LOG")" "$BACKUP_BASE"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG"; }

log "=== Starting Full Backup ==="

# Filesystem backup
log "Backing up /etc and /opt..."
tar -czf "$BACKUP_BASE/etc-$(date +%Y%m%d).tar.gz" /etc /opt/cloudera/server/conf 2>>"$LOG"

# MySQL backup
if systemctl is-active --quiet mysqld; then
    log "Backing up MySQL..."
    mysqldump --all-databases --single-transaction | gzip > "$BACKUP_BASE/mysql-$(date +%Y%m%d).sql.gz"
fi

# PostgreSQL backup
if systemctl is-active --quiet postgresql; then
    log "Backing up PostgreSQL..."
    sudo -u postgres pg_dumpall | gzip > "$BACKUP_BASE/pgsql-$(date +%Y%m%d).sql.gz"
fi

log "=== Backup Complete ==="
