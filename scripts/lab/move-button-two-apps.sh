# The button that moves an app to the other screen: two apps, folded, quick presses
# needs: lib
kgx >/dev/null 2>&1 & sleep 3; tap 1385 600 1392 900; gnome-calculator >/dev/null 2>&1 & sleep 3; kb false; shot 00-two; bm; shot 01-calc-over-terminal; bm; shot 02-back
tap 300 300 1392 900; kb false; bm; shot 03-terminal-over-calc; bh; shot 04-home; tap 113 300 1392 900; sleep 2; shot 05-calc-from-icon; fold 358 "one panel"; shot 06-folded; fold 180 "both panels"; shot 07-open; bm; bm; bm; shot 08-three
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; pgrep -c "phosh$|phoc$"
