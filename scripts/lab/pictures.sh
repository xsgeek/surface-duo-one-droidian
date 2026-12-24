# The pictures for the README. docs/BUILDING.md says how to take them.
# needs: lib
hover() { { sed '/^move(x1, y1)/,$d' /root/lab/drag.py; echo 'move(x1, y1); roundtrip(7)'; } > /tmp/hover.py; python3 /tmp/hover.py $1 $2 0 0 $3 $4; }   # the pointer out of the way: on the hinge, or in the corner
twice() { python3 /tmp/twice.py $1 $2 0 0 $3 $4; }
{ sed '/^move(x1, y1)/,$d' /root/lab/drag.py; cat <<'P'
move(x1, y1); roundtrip(7); time.sleep(0.1)
for i in range(2): button(1); time.sleep(0.05); button(0); roundtrip(8 + i); time.sleep(0.1)
P
} > /tmp/twice.py
gsettings set org.gnome.desktop.interface clock-format 24h
mkdir -p ~/Documents; printf 'Shopping\n\n- coffee\n- bread\n- stamps\n\nCall the garage before noon.\nBook the train for Friday.\n' > ~/Documents/Notes.txt
hover 696 100 1392 900; shot launcher
fold 358 "one panel"; sleep 1; hover 674 899 675 900; shot one-launcher; fold 180 "both panels"; sleep 1
hover 300 860 1392 900   # a new app opens on the screen touched last
gnome-text-editor ~/Documents/Notes.txt >/dev/null 2>&1 & sleep 4; kb false; hover 696 100 1392 900; shot app-and-launcher
hover 1385 600 1392 900; gnome-calendar >/dev/null 2>&1 & sleep 5; kb false; hover 696 100 1392 900; shot two-apps
twice 522 887 1392 900; hover 696 100 1392 900; shot open-apps
tap 696 200 1392 900; sleep 1; tap 300 600 1392 900; turn 1; sleep 1; kb true; hover 440 696 900 1392; shot portrait-typing
kb false; turn 0; sleep 1; fold 358 "one panel"; sleep 1; hover 674 899 675 900
twice 337 885 675 900; hover 674 899 675 900; shot one-open-apps
tap 337 200 675 900; kb false; hover 674 899 675 900; shot one-app
