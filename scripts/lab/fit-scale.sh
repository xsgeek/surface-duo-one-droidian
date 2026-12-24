# An app too tall for its area keeps its size: turned, with and without the keyboard
# needs: lib
gnome-calculator >/dev/null 2>&1 & sleep 3; g() { sleep 1.6; grim -s 1 /tmp/shots/$1.png; }
turn 1; g 00-p90; kb true; g 01-p90-kbd; sleep 4; g 02-p90-kbd-later; kb false; g 03-p90-kbd-gone; turn 3; g 04-p270; kb true; g 05-p270-kbd; turn 0; g 06-landscape-kbd; kb false; g 07-landscape
