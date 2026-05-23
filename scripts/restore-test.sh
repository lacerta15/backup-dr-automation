#!/bin/bash
# Automated restore testing — verify backup integrity
BACKUP_DIR="${1:-/backup}"
TEST_DIR="/tmp/restore-test-$(date +%Y%m%d)"
mkdir -p "$TEST_DIR"

echo "Testing backup integrity in $BACKUP_DIR..."
PASS=0; FAIL=0

for f in "$BACKUP_DIR"/*.tar.gz; do
    if tar -tzf "$f" >/dev/null 2>&1; then
        echo "[OK]  $f"
        ((PASS++))
    else
        echo "[ERR] $f — CORRUPT"
        ((FAIL++))
    fi
done

for f in "$BACKUP_DIR"/*.sql.gz; do
    if gzip -t "$f" 2>/dev/null; then
        echo "[OK]  $f"
        ((PASS++))
    else
        echo "[ERR] $f — CORRUPT"
        ((FAIL++))
    fi
done

echo "Result: $PASS OK, $FAIL FAILED"
rm -rf "$TEST_DIR"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
