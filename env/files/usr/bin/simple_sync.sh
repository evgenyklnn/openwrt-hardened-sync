#!/bin/sh
PEER="$1"
[ -z "$PEER" ] && exit 1

ENABLED=$(uci -q get simple_sync.$PEER.enabled)
[ "$ENABLED" != "1" ] && exit 0

REMOTE_IP=$(uci -q get simple_sync.$PEER.remote_ip)
PORT=$(uci -q get simple_sync.$PEER.port)
L_DIR=$(uci -q get simple_sync.$PEER.local_dir)
R_DIR=$(uci -q get simple_sync.$PEER.remote_dir)

STATUS_FILE="/var/run/simple_sync_${PEER}.status"
LOG_FILE="/var/log/rsync_${PEER}.log"

echo "Sync started..." > "$STATUS_FILE"

rsync -avz -e "dbclient -i /root/.ssh/id_ed25519 -y -p $PORT" "$L_DIR/" "root@$REMOTE_IP:$R_DIR/" > "$LOG_FILE" 2>&1

if [ $? -eq 0 ]; then
    echo "Success: $(date '+%Y-%m-%d %H:%M:%S')" > "$STATUS_FILE"
else
    echo "Error: $(date '+%Y-%m-%d %H:%M:%S'). Check $LOG_FILE" > "$STATUS_FILE"
fi