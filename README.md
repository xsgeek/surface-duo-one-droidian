# Surface Duo One: Droidian on two screens, and on one

Changes to Droidian's shell that make a Microsoft Surface Duo (the first one) behave like a phone with two screens
and, opened all the way around until the screens are back to back, like a phone with one.

- **A home bar** that is always there: Back, Home, move the app to the other screen, keyboard.
- **Turning:** an app belongs to a physical screen and stays on it, whichever way the phone is held.
- **One-screen mode:** past 220 degrees only the right screen, the one with the camera, is used. The other is powered off.
- **The keyboard** stands on the screen opposite the app you type in; in portrait on the lower screen.
- **Offline dictation** from the keyboard's speech button.
- **A finger** for password prompts and `sudo`, not only for the lock screen.
- **Fixes:** the shell crashed on some calls, the call-sound helper crashed at every change into or out of a call,
  windows shrank a little at every redraw, and more.

What it does in detail: [docs/BEHAVIOR.md](docs/BEHAVIOR.md).

## What this is not

It is not a system you can flash. The kernel, firmware glue, touch, Wi-Fi, sound and hinge sensor come from the
[Surface Duo port of Droidian](https://github.com/alghiffaryfa19/surfaceduo-droidian), which has to be installed first.
This repository replaces the shell's programs on top of it. Half of the patches it needs are the port's own; they are
kept apart, in `base/`, with their author's name. See [CREDITS.md](CREDITS.md).

It is made for exactly one combination: **Surface Duo 1, Droidian 102, the port at the commit in
[`scripts/sources.env`](scripts/sources.env)**. The installers refuse other versions of the programs. It is used daily on
one phone; nobody else has tried it. You can lose data or the use of your phone. Read the port's safety notes first.

## Status

| Part | State |
|---|---|
| Home bar, move button, turning, two apps | In daily use |
| One-screen mode, the other screen off, icons rearranged | In daily use |
| Clean picture in one-screen mode (phoc 0033) | Checked on the phone by command; new |
| Power button ignored while folding (phosh 0024) | Passes in the lab, on the phone since 2026-12-24; new |
| Dictation, fingerprint for prompts and `sudo` | In use |
| Double tap on Home for the open apps | Being worked on, not in here yet |
| `scripts/phone/install-shell.sh` | Installing and undoing rehearsed on a copy of the system; the phone itself was set up with earlier scripts |

Known gaps are at the end of [docs/BEHAVIOR.md](docs/BEHAVIOR.md).

## Layout

| Folder | What is in it | Whose |
|---|---|---|
| `base/` | 33 patches from the port that ours stand on: phoc 18, phosh 12, keyboard 3 | Ivan Verbovoy |
| `patches/` | our patches on top: phoc 15, phosh 12, keyboard 6, callaudiod 1 | this project; keyboard 0006 and 0007 come from Guido Günther |
| `shell/` | helpers and style sheet; `sfduo-posture`, `sfduo-fingerprint` and `gtk.css.in` are the port's, changed | both |
| `fingerprint/`, `speech/` | the login module and the Fingers app; the dictation service | this project |
| `scripts/` | get the sources, build, install and undo, try it without a phone | this project |
| `docs/` | behavior, building, installing, the patches, what we learned | both, see CREDITS |

## Start here

1. [docs/BUILDING.md](docs/BUILDING.md): build the programs on an arm64 Linux machine.
2. [docs/INSTALLING.md](docs/INSTALLING.md): put them on the phone, and take them off again.
3. [docs/PATCHES.md](docs/PATCHES.md) and [docs/FINDINGS.md](docs/FINDINGS.md) if you want to change something.

## License

Several, by part: [LICENSE](LICENSE).
