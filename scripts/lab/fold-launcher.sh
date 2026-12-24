# The launcher folded to one screen and opened again, from landscape and portrait, with one and two apps open
# needs: lib
kgx >/dev/null 2>&1 & sleep 3; kb false; bh; shot 00-home-app-open; fold 358 "one panel"; shot 01-folded; fold 180 "both panels"; shot 02-open
turn 1; fold 358 "one panel"; shot 03-folded-from-portrait; fold 180 "both panels"; turn 0; shot 04-open
gnome-calculator >/dev/null 2>&1 & sleep 3; bh; fold 358 "one panel"; shot 05-folded-two-apps; fold 180 "both panels"; shot 06-open; fold 358 "one panel"; shot 07-folded-again
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh"; pgrep -c "phosh$|phoc$"
