#!/bin/bash
DEST_SITE=$1
SRC_SITE=$2
SRC_BACKUP_DIR="/home/frappe/frappe-bench/sites/$SRC_SITE/private/backups"
BENCH_APPS_DIR="/home/frappe/frappe-bench/apps"
cd /home/frappe/frappe-bench || exit
APPS_JSON="$SRC_BACKUP_DIR/installed_apps.json"
if [ ! -f "$APPS_JSON" ]; then
  echo "ERROR: installed_apps.json not found"
  exit 1
fi
APPS=$(jq -r '.[]' "$APPS_JSON")
declare -A CUSTOM_APPS
CUSTOM_APPS[hr_customization]="https://github.com/techWassal/Customized-HR-ERPNext.git"
CUSTOM_APPS[fleet_management]="https://github.com/techWassal/Fleet-ERPNext.git"
CUSTOM_APPS[saas]="https://github.com/techWassal/SaaS-ERPNext.git"
CUSTOM_APPS[admin_app]="https://github.com/techWassal/Admin-ERPNext.git"
for APP in $APPS; do
  if [ ! -d "$BENCH_APPS_DIR/$APP" ]; then
    if [[ -n "${CUSTOM_APPS[$APP]}" ]]; then
      bench get-app "$APP" "${CUSTOM_APPS[$APP]}"
    else
      bench get-app "$APP"
    fi
  fi
  bench --site "$DEST_SITE" install-app "$APP"
done
bench --site "$DEST_SITE" migrate
DB_FILE=$(ls -t "$SRC_BACKUP_DIR"/*-database.sql.gz | head -n 1)
bench --site "$DEST_SITE" --force restore "$DB_FILE"
FILES_TAR=$(ls -t "$SRC_BACKUP_DIR"/*-files.tar | head -n 1)
PRIVATE_TAR=$(ls -t "$SRC_BACKUP_DIR"/*-private-files.tar | head -n 1)
tar -xf "$FILES_TAR" -C "sites/$DEST_SITE/public/"
tar -xf "$PRIVATE_TAR" -C "sites/$DEST_SITE/private/"
bench --site "$DEST_SITE" migrate
bench --site "$DEST_SITE" clear-cache
echo "Restore complete"
