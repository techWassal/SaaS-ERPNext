#!/bin/bash
# Usage: ./backup_site.sh admin.wassal.cloud
SITE=$1
BACKUP_DIR="/home/frappe/frappe-bench/sites/$SITE/private/backups"
cd /home/frappe/frappe-bench || exit
echo "🔹 Taking backup for $SITE ..."
bench --site "$SITE" backup --with-files
echo "🔹 Creating installed_apps.json ..."
bench --site "$SITE" list-apps | awk '{print $1}' | jq -R . | jq -s . > "$BACKUP_DIR/installed_apps.json"
echo "✅ Backup complete. Files stored in $BACKUP_DIR"
