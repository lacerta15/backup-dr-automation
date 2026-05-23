#!/bin/bash
# DR Failover script — promotes standby to primary
PRIMARY="${DR_PRIMARY:-primary.example.com}"
STANDBY="${DR_STANDBY:-standby.example.com}"

echo "=== DR Failover: $PRIMARY -> $STANDBY ==="
read -p "Confirm failover? [yes/NO]: " CONFIRM
[ "$CONFIRM" != "yes" ] && exit 0

# Promote PostgreSQL standby
ssh "$STANDBY" "sudo -u postgres pg_ctl promote -D /var/lib/pgsql/data"

# Update DNS / load balancer
echo "Update DNS to point to $STANDBY"
echo "Failover complete. Verify application connectivity."
