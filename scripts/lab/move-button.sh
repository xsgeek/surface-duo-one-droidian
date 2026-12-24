# The button that moves an app to the other screen: one app, keyboard, turned
# needs: lib
shot 00-no-app; bm; kgx >/dev/null 2>&1 & sleep 3; kb false; shot 01-left; bm; shot 02-moved-right; bm; shot 03-back-left; kb true; shot 04-kbd; bm; shot 05-moved-kbd; tap 80 660 1392 900; shot 06-typed
kb false; sleep 1; turn 1; shot 07-90; turn 2; shot 08-180; bm; shot 09-180-moved; turn 0; shot 10-0
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; pgrep -c "phosh$|phoc$"
