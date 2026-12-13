#!/bin/sh
# grocy container bootstrap: prepare the persistent data dir, then start
# php-fpm (background) and nginx (foreground via CMD).
set -e

DATAPATH="${GROCY_DATAPATH:-/data}"

mkdir -p "$DATAPATH"
if [ ! -f "$DATAPATH/config.php" ]; then
  echo "bootstrapping $DATAPATH/config.php from config-dist.php"
  cp /app/config-dist.php "$DATAPATH/config.php"
fi
mkdir -p "$DATAPATH/viewcache" "$DATAPATH/settingoverrides" "$DATAPATH/backups"
chown -R www-data:www-data "$DATAPATH"

php-fpm -D

exec "$@"
