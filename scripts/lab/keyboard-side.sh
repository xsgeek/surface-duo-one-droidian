# The keyboard opposite the app typed in: one app, two, turned, folded
# needs: lib
kgx >/dev/null 2>&1 & sleep 3; kb true; shot 00-left-app; tap 1385 600 1392 900; kb false; sleep 1; tap 1385 600 1392 900; python3 /tmp/keys.py & sleep 3; kb true; shot 01-two-right-focus
tap 217 660 1392 900; shot 02-typed-e; tap 300 200 1392 900; shot 03-two-left-focus; tap 1000 200 1392 900; shot 04-right-again
turn 1; shot 05-90; turn 0; shot 06-back; fold 358 "one panel"; shot 07-folded; fold 180 "both panels"; shot 08-open
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; pgrep -c "phosh$|phoc$"
