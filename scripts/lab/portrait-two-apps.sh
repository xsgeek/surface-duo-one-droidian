# Portrait with two apps: the keyboard over the lower one, moving apps up and down
# needs: lib
pm() { tap 562 1379 900 1392; }; pk() { tap 787 1379 900 1392; }
kgx >/dev/null 2>&1 & sleep 3; tap 1385 600 1392 900; python3 /tmp/keys.py & sleep 3; kb false; turn 1; shot 00-two; pk; shot 01-kbd-over-lower; pk; shot 02-kbd-gone
pm; shot 03-moved-up; pm; shot 04-moved-down; tap 450 300 900 1392; kb true; shot 05-upper-active-kbd; pm; shot 06-moved-down-kbd; pm; kb false; turn 0; shot 07-landscape; turn 3; shot 08-270; fold 358 "one panel"; kb true; shot 09-folded-kbd
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; pgrep -c "phosh$|phoc$"
