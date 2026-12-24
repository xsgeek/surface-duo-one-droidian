# Home tapped twice shows the open apps: both screens, one, portrait; swiped away, chosen; a slow double tap is a single one
# needs: lib
{ sed '/^move(x1, y1)/,$d' /root/lab/drag.py; cat <<'P'
gap=float(sys.argv[7])/1000; move(x1,y1); roundtrip(7); time.sleep(0.1)
for i in range(2): button(1); time.sleep(0.05); button(0); roundtrip(8+i); time.sleep(gap if not i else 0)
P
} > /tmp/twice.py
twice() { python3 /tmp/twice.py $1 $2 0 0 $3 $4 $5; }
apps() { echo "   $1: calculator $(pgrep -c gnome-calculato), terminal $(pgrep -c kgx)"; }
kgx >/dev/null 2>&1 & sleep 3; tap 1290 260 1392 900; gnome-calculator >/dev/null 2>&1 & sleep 3; kb false; shot 00-two-apps
twice 522 887 1392 900 100; shot 01-double
python3 /root/lab/drag.py 696 200 696 20 1392 900 0.2; shot 02-swiped-up; apps "after swiping the calculator up"
gnome-calculator >/dev/null 2>&1 & sleep 3; twice 522 887 1392 900 180; shot 03-double-again; tap 696 200 1392 900; shot 04-chosen
bh; shot 05-single; twice 522 887 1392 900 600; shot 06-slow-double-is-single
fold 358 "one panel"; shot 07-one-screen
twice 337 885 675 900 100; shot 08-one-double; tap 337 200 675 900; shot 09-one-chosen
twice 337 885 675 900 150; shot 10-one-double-again; python3 /root/lab/drag.py 337 200 337 10 675 900 0.2; shot 11-one-swiped-up; apps "after swiping one up"
tap 337 885 675 900; shot 12-one-single
fold 180 "both panels"; turn 1; twice 338 1379 900 1392 100; shot 13-portrait-double; turn 0
grep -acE 'CRITICAL|assert' /tmp/phosh.log
