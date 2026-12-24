#!/bin/sh
CRON_FILE="/etc/crontabs/root"
touch $CRON_FILE

sed -i '/simple_sync.sh/d' $CRON_FILE

for peer in $(uci show simple_sync | grep '=peer' | cut -d. -f2 | cut -d= -f1); do
    ENABLED=$(uci -q get simple_sync.$peer.enabled)
    CRON=$(uci -q get simple_sync.$peer.cron_schedule)
    
    if [ "$ENABLED" = "1" ] && [ -n "$CRON" ]; then
        echo "$CRON /usr/bin/simple_sync.sh $peer" >> $CRON_FILE
    fi
done

/etc/init.d/cron restart