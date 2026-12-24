# The bar along the bottom and the cards of the open apps
# needs: lib
kgx >/dev/null 2>&1 & sleep 3; tap 1290 260 1392 900 & gnome-calculator >/dev/null 2>&1 & sleep 3; grim -s 1 /tmp/shots/00-kbd.png; kb false; sleep 2; grim -s 1 /tmp/shots/01-kbd-gone.png
bh; sleep 1; python3 /root/lab/drag.py 300 898 300 877 1392 900; sleep 2; grim -s 1 /tmp/shots/02-cards.png
tap 696 200 1392 900; sleep 2; grim -s 1 /tmp/shots/03-after2s.png; sleep 12; grim -s 1 /tmp/shots/04-after14s.png
kb true; sleep 2; grim -s 1 /tmp/shots/05-kbd.png; kb false; sleep 2; grim -s 1 /tmp/shots/06-kbd-gone.png; cmp /tmp/shots/01-kbd-gone.png /tmp/shots/06-kbd-gone.png
