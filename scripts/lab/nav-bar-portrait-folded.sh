# The bar along the bottom, turned and folded
# needs: lib
kgx >/dev/null 2>&1 & sleep 3; turn 1; shot 00-portrait
kb true; shot 01-portrait-kbd
kb false; tap 337 1379 900 1392; shot 02-portrait-square
python3 /root/lab/drag.py 450 1390 450 1368 900 1392; shot 03-portrait-pulled
turn 0; fold 358 "one panel"; shot 04-folded
tap 337 887 675 900; shot 05-folded-square
tap 562 887 675 900; shot 06-folded-kbd
fold 180 "both panels"; shot 07-open

grep -aE "Launcher|Overview|Setting state|Home on" /tmp/phosh.log | tail -20 | cut -c1-120
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; grep -ahE "CRITICAL|assert" /tmp/phosh.log /tmp/phoc.log | sort | uniq -c | head -5; pgrep -c "phosh$|phoc$"
