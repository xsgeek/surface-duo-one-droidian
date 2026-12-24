#!/bin/bash
# On the phone as root: the offline dictation service, or take it away again. Needs the keyboard with the speech button
# (install-shell.sh); without this service that button stays hidden. Expects /root/speech-out with SHA256SUMS:
# sfduo-speech, sfduo-speech.socket, sfduo-speech.service, libvosk.so, model.tar
#   install-speech.sh            install and start listening on 127.0.0.1:2700
#   install-speech.sh --restore  remove all of it
set -e; S=/root/speech-out; P=/usr/lib/sfduo/speech; U=/etc/systemd/user; D=/userdata/sfduo-speech
us() { systemctl --user -M droidian@ "$@"; }
if [ "$1" = --restore ]; then
    us stop sfduo-speech.socket sfduo-speech.service 2>/dev/null || true
    systemctl --global disable sfduo-speech.socket 2>/dev/null || true
    rm -rf /usr/lib/sfduo/speech /userdata/sfduo-speech; rm -f $U/sfduo-speech.socket $U/sfduo-speech.service
    us daemon-reload; echo SPEECH_REMOVED; exit
fi
[ -z "$1" ] || { echo "unknown option $1"; exit 1; }
(cd $S && sha256sum -c SHA256SUMS)
mountpoint -q /userdata || { echo "NO_USERDATA"; exit 1; }
install -Dm755 $S/sfduo-speech $P/sfduo-speech
install -Dm644 -t $U $S/sfduo-speech.socket $S/sfduo-speech.service
install -d -m755 $D $D/vosk; install -m644 $S/libvosk.so $D/vosk/libvosk.so
rm -rf /userdata/sfduo-speech/vosk/model; mkdir $D/vosk/model; tar -C $D/vosk/model --no-same-owner -xf $S/model.tar
chown -R root:root $D; chmod -R u=rwX,go=rX $D
systemctl --global enable sfduo-speech.socket; us daemon-reload; us stop sfduo-speech.service 2>/dev/null || true; us restart sfduo-speech.socket
us is-active sfduo-speech.socket; ss -ltnH 'sport = :2700'; echo SPEECH_INSTALLED
