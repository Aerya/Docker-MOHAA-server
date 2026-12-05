#!/bin/sh
set -eu
interval=${STUFF_SYNC_INTERVAL:-60}
case "$interval" in ''|*[!0-9]*) echo 'STUFF_SYNC_INTERVAL doit être un entier positif ou nul.' >&2; exit 1 ;; esac
if [ ! -w /config ]; then
    echo '/config doit être accessible en écriture à UID:GID 10001:10001.' >&2
    exit 1
fi
if [ ! -e /config/server.cfg ]; then
    cp /defaults/server.cfg /config/server.cfg
fi
sync_stuff() {
    if [ -d /stuff/main ]; then
        # Preserve permissions and configuration; never follow links from the overlay.
        rsync -r --no-links --exclude=server.cfg /stuff/main/ /app/main/
    fi
}
sync_stuff
ln -sfn /config/server.cfg /app/main/server.cfg
if [ "$interval" -gt 0 ]; then
    (
        while sleep "$interval"; do
            sync_stuff || echo 'Échec de synchronisation /stuff/main.' >&2
        done
    ) &
fi
export LD_PRELOAD=/usr/local/lib/mohaa-net-i386.so
exec /app/mohaa_lnxded +set dedicated 1 +set net_ip 0.0.0.0 +set net_port 12203 +set sv_punkbuster 0 +exec server.cfg "$@"
