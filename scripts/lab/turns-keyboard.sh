# Case B: typing on the upper screen, then turned half round through landscape
# needs: lib
kgx >/dev/null 2>&1 & sleep 3; turn 1; kb true; shot 00-90-kbd
turn 0; shot 01-0-kbd; turn 3; shot 02-270-kbd; sleep 5; shot 03-later; kb false; shot 04-270-nokbd; kb true; shot 05-270-kbd-again
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; pgrep -c "phosh$|phoc$"
