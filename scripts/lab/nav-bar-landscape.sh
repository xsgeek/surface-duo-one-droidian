# The bar along the bottom: back, keyboard, home, pulled up
# needs: lib
shot 00-home
python3 /tmp/keys.py > /tmp/keys.log 2>&1 & sleep 3; shot 01-app
bl; sleep 0.5; echo "back gives: $(cat /tmp/keys.log | tail -2)"
echo "osk $(osk)"; bk; sleep 1; echo "osk after tap $(osk)"; shot 02-kbd-toggled
bk; sleep 1; echo "osk after 2nd tap $(osk)"; shot 03-kbd-toggled-back
bh; shot 04-square
python3 /root/lab/drag.py 300 898 300 877 1392 900; shot 05-pulled-up
tail -5 /tmp/keys.log

grep -aE "Launcher|Overview|Setting state|Home on" /tmp/phosh.log | tail -20 | cut -c1-120
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; grep -ahE "CRITICAL|assert" /tmp/phosh.log /tmp/phoc.log | sort | uniq -c | head -5; pgrep -c "phosh$|phoc$"
