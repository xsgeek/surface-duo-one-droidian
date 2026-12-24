# Calls over LTE

What our phone needed on top of the port before it could make and take calls. With one US carrier, calls work in both directions,
with sound, and so do texts and mobile data.

> **Emergency calls have never been tested. Do not rely on this phone for them.** Tones for phone menus and voicemail do not
> work: the plugin has no code for them. Do not expect Wi-Fi calling.

## Why anything is needed

Carriers that have no 2G or 3G left carry a call only as voice over LTE. On this phone that is done by closed software in the
modem and on the vendor partition. Linux has to start it and ask it for a call. Four things were in the way:

| Problem | Remedy here |
|---|---|
| Droidian's Android container switches off two of Qualcomm's helpers, `imsdatadaemon` and `ims_rtp_daemon`. Without them our phone never registered for voice over LTE | `sfduo-ims-daemon` starts them the way Android would, with `sfduo-ims-data.service` and `sfduo-ims-rtp.service` |
| ofono has to ask the modem for such a call in Qualcomm's own way | the open plugin [ofono-binder-plugin-ext-qti](https://github.com/droidian/ofono-binder-plugin-ext-qti), with `patches/qti/0001`: send the call details when dialling |
| The plugin could crash ofono soon after starting, and ofono then hung: no signal | `patches/qti/0002`, and `sfduo-ofono-watchdog`, which looks once a minute whether ofono answers |
| Sometimes calls were ready but there was no mobile data after starting, or the shell saw no SIM | `sfduo-modem-online` gets the modem ready before ModemManager starts; `sfduo-data-up` connects data again if it was dropped while starting |

The two helpers themselves are closed programs that are already on your phone. They are not included here.

## Install

`build.sh` puts everything in `out/calling`. Copy that folder to the phone, and there:

```
sudo bash calling/install-calling.sh
```

Then **restart the phone**. Nothing changes before that. The way back, also with a restart:

```
sudo bash calling/install-calling.sh --restore
```

## Check

A minute and a half after the restart, on the phone:

```
busctl --system call org.ofono /ril_0 org.ofono.IpMultimediaSystem GetProperties
```

`"Registered" b true` and `"VoiceCapable" b true` mean that calls over LTE are ready. Then call another phone, and let it call
you.

| If not | Try |
|---|---|
| Neither is true | `systemctl status sfduo-ims-data sfduo-ims-rtp`: both must be running |
| No network at all, on a new installation | Restart once more. On a fresh system the first attempt was refused on our phone, and later ones went through |
| Still no network | **Try the SIM in another phone, or this phone with its original Android.** Some carriers only let phones on that they know. No software here can change that |
| Registered, but calls fail | `journalctl -b -u ofono`. It can contain phone numbers and your SIM's number; remove them before you show it to anyone |

## What has been tested

- These fixes have run on our one phone, with one US carrier, since 17 December 2026.
- **This installer is new.** Installing and undoing were rehearsed on a copy of the system. On our phone the same fixes were put
  in place by hand.

## Whose work

The plugin is by Jolla, Slava Monich and Marius Gripsgard of UBports, packaged by Droidian. The dialling fix was found by
`dadrickpistachio`, who reported it with a Pixel 3a in [issue 1](https://github.com/droidian/ofono-binder-plugin-ext-qti/issues/1).
