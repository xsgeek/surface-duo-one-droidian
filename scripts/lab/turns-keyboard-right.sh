# One app opened on the right, turned with the keyboard up; its first picture once showed rotation case D
# needs: lib
tap 1385 600 1392 900; kgx >/dev/null 2>&1 & sleep 3; shot 00-landscape; turn 3; shot 01-t270
kb true; shot 02-t270-kbd; turn 1; shot 03-90-kbd; sleep 8; shot 04-later
kb false; shot 05-90-nokbd; turn 3; shot 06-270
echo "CRIT: $(grep -acE "CRITICAL|assert|Segm" /tmp/phosh.log) phosh, $(grep -acE "CRITICAL|assert|Segm" /tmp/phoc.log) phoc"; pgrep -c "phosh$|phoc$"
