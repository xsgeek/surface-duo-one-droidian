# Home after an overview beside one app: the desktop comes back, and the app keeps its card once it has run for 30 s
# needs: lib
{ sed '/^move(x1, y1)/,$d' /root/lab/drag.py; cat <<'P'
gap=float(sys.argv[7])/1000; move(x1,y1); roundtrip(7); time.sleep(0.1)
for i in range(2): button(1); time.sleep(0.05); button(0); roundtrip(8+i); time.sleep(gap if not i else 0)
P
} > /tmp/twice.py
twice() { python3 /tmp/twice.py $1 $2 0 0 $3 $4 $5; }
gsettings set sm.puri.phosh favorites "['org.gnome.Calculator.desktop','org.gnome.Settings.desktop','org.gnome.Calendar.desktop']"; kb false; sleep 1
dbl() { twice 522 887 1392 900 120; }
tap 116 142 1392 900; sleep 3; dbl; shot 01-overview; bh; shot 02-launcher; dbl; shot 03-overview; bh; sleep 0.1; dbl; shot 04-hurry
tap 696 200 1392 900; sleep 28; shot 05-app-back-30s; dbl; shot 06-overview-card-kept; bh; shot 07-launcher; fold 358 "one panel"; twice 337 885 675 900 120; shot 08-one-overview; tap 337 885 675 900; shot 09-one-launcher
fold 180 "both panels"; shot 10-open
echo "missing $(grep -ac 'present a toplevel' /tmp/phosh.log), lost $(grep -ac 'should not be reached' /tmp/phosh.log), critical $(grep -acE 'CRITICAL|assert' /tmp/phosh.log)"
