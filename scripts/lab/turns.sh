# Two apps through a full circle of quarter turns, then a half turn at once
# needs: lib
kgx >/dev/null 2>&1 & sleep 3; tap 1385 600 1392 900; gnome-calculator >/dev/null 2>&1 & sleep 3; shot 00-landscape
turn 1; shot 01-t90; size; turn 2; shot 02-t180; size; turn 3; shot 03-t270; size; turn 0; shot 04-t0
turn 2; shot 05-0to180
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; pgrep -c "phosh$|phoc$"
