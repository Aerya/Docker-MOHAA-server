#!/bin/sh
# Run only against the disposable CI image; no published ports or host data.
set -eu
name=mohaa-test
trap 'docker logs "$name"; docker rm -fv "$name"' EXIT
wait_server() {
    for _attempt in $(seq 1 20); do
        if docker exec "$name" python3 /usr/local/lib/mohaa-healthcheck.py; then
            return 0
        fi
        test "$(docker inspect --format='{{.State.Running}}' "$name")" = true
        sleep 2
    done
    return 1
}
docker run -d --name "$name" --cap-drop ALL --security-opt no-new-privileges:true \
    -e STUFF_SYNC_INTERVAL=1 mohaa:test
wait_server
test "$(docker exec "$name" id -u)" = 10001
docker exec "$name" test -s /config/server.cfg
# Check that a live overlay is copied, links ignored, and config never replaced.
docker exec "$name" sh -c 'echo "// persistence-marker" >> /config/server.cfg; echo OVERRIDE > /stuff/main/server.cfg; echo overlay-marker > /stuff/main/smoke-marker.txt; ln -s /etc/passwd /stuff/main/unsafe-link'
for _attempt in $(seq 1 10); do
    if docker exec "$name" test -f /app/main/smoke-marker.txt; then break; fi
    sleep 1
done
docker exec "$name" grep -q overlay-marker /app/main/smoke-marker.txt
docker exec "$name" sh -c 'test ! -e /app/main/unsafe-link && ! grep -q OVERRIDE /config/server.cfg'
docker restart --time 15 "$name"
wait_server
docker exec "$name" grep -q persistence-marker /config/server.cfg
docker stop --time 15 "$name"
test "$(docker inspect --format='{{.State.ExitCode}}' "$name")" != 137
