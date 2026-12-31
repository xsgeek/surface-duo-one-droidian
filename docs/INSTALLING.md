# Installing, and going back

## Before

- The [port](https://github.com/alghiffaryfa19/surfaceduo-droidian) is installed and works, on Droidian 102, without
  item-shell.
- **The hinge sensor works.** One-screen mode needs it, and the port's package may not bring it built: see the port's
  `sensorfw-hinge-patch/README.md`. To check, on the phone as the session's user, turning the hinge between two calls:
  `busctl --user get-property org.sfduo.Posture /org/sfduo/Posture org.sfduo.Posture Raw`
- `wlr-randr` and `binder-call` (package `libgbinder-tools`) are on the phone.
- You can reach the phone over SSH as root, by key. If the screens stay dark, that is your way back in.
- You have a backup.

## The shell

Copy `out/shell` to the phone. **This restarts the shell, so open apps close:**

```
sudo bash shell/install-shell.sh
```

It checks the versions, keeps every file it replaces in `/var/lib/surface-duo-one/before`, and stops if a call is active.
Everything back to how it was:

```
sudo bash shell/install-shell.sh --restore
```

It also sets larger touch sizes for GTK 4 apps ([BEHAVIOR.md](BEHAVIOR.md)). A `~/.config/gtk-4.0/gtk.css` of your own is left as it
is, and then the sizes in it count.

The copies of Droidian's programs that the port's scripts make (`*.stock`) stay. Undo the fingerprint part first if you installed it: both replace `sfduo-fingerprint`.

After installing, with the phone open flat, awake and unlocked, run as root:

| Script in `scripts/phone/` | What it checks |
|---|---|
| `check-panel-fold.sh` | goes through folding without a fold, also asleep. Switching should take well under a second; look at `/tmp/fold.png` |
| `check-panel-redraw.sh` | small changes do not scramble the one-screen picture |
| `check-panel-drawing.sh` | new pictures reach the screen in both modes |

They take screenshots, so close anything private. Only then fold it by hand.

**If the screens stay dark:** open the phone flat, wait 20 seconds, and over SSH as the session's user:
`WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/run/user/$(id -u) wlr-randr --output HWCOMPOSER-1 --custom-mode 2784x1800@60`

## Calls over LTE

Copy `out/calling`, then `sudo bash calling/install-calling.sh`, and restart the phone. What it does, how to check it and what is
untested: [`../calling/README.md`](../calling/README.md).

## A restart that does not get stuck

Nothing to build. Copy the folder `shutdown/` of this repository, then `sudo bash shutdown/install-shutdown.sh`. Why, and what is
tested: [`../shutdown/README.md`](../shutdown/README.md).

## The built-in eSIM

Nothing to build. Copy the folder `esim/` of this repository, then `sudo bash esim/install-esim.sh`. How to use it, and what is
tested: [`../esim/README.md`](../esim/README.md).

## A finger for prompts and sudo

Read [`../fingerprint/README.md`](../fingerprint/README.md) first. Copy `out/fingerprint`, **keep a root SSH session open**, and:

```
sudo bash fingerprint/install-finger.sh prompts
sudo bash fingerprint/install-finger.sh sudo        # once prompts have proved themselves
sudo bash fingerprint/install-finger.sh --restore   # every file back
```

## Dictation

Get `libvosk.so` from the Vosk 0.3.45 aarch64 wheel and an English Vosk model
([alphacephei.com/vosk](https://alphacephei.com/vosk/)). Add both to `out/speech` as `libvosk.so` and `model.tar` (the
contents of the model's folder, not the folder itself), then:

```
cd out/speech && sha256sum sfduo-speech* libvosk.so model.tar > SHA256SUMS
```

Copy the folder to the phone as `/root/speech-out`, then `sudo bash /root/speech-out/install-speech.sh`. `--restore` removes
it. It needs a `/userdata` partition with room for the model.

## Droidian upgrades

An upgrade of phoc, phosh or the keyboard overwrites the program with Droidian's, and the port's scripts then leave it
alone. The two-screen behavior is gone until the patches are built for the new version. An upgrade of ofono may no longer fit the
plugin for calls. An upgrade of the port's package
replaces the helpers; install again after it.
