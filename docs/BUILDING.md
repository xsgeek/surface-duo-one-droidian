# Building

This page is about the shell and the other programs. The kernel is separate, and also builds on Intel and AMD:
[kernel/README.md](../kernel/README.md).

The programs have to be built against exactly the libraries on the phone. `build.sh` does that in a copy-on-write layer
over an image of the phone's root file system, which is only read.

## What you need

- An **arm64** Linux machine with root, `git`, overlayfs and loop mounts. WSL on Windows on Arm works. About 8 GB of disk, the download included.
- `ROOTFS.img`: an ext4 image of the **Droidian 102** root file system. The nightly for `api30 arm64` (phosh phone) has it as
  `data/rootfs.img`. The versions of the four programs must be the ones the installer checks for; a newer nightly will not do.
- The internet, for the sources and Droidian's packages.

## Build

```
sudo scripts/build.sh /path/to/ROOTFS.img
```

- `scripts/fetch.sh` gets phoc, phosh, phosh-osk-stevia, callaudiod and the plugin for calls at the commits in `scripts/sources.env`, puts
  `base/` and then `patches/` on them as commits, and gets the port. It needs no root and can be run alone.
- If installing the build tools changes one of the phone's libraries, the build stops: the result would not fit.
- The result is `out/shell`, `out/calling`, `out/fingerprint` and `out/speech`. `work/` is kept for the next build; remove it to start
  clean.

## Changing something

Each program in `work/src/` is a git repository with one commit per patch.

1. Change it, commit, and build again with `build.sh`.
2. Export the commit: `git format-patch -1 --start-number 34 -o ../../../patches/phoc` (the next free number).
3. Describe it in [PATCHES.md](PATCHES.md).

## Trying it without a phone

```
sudo scripts/lab/run.sh /path/to/ROOTFS.img turns
```

This starts the built shell without a display, at the Duo's size, with a pretend hinge, and takes screenshots. They are in
`work/lab/<name>/shots`; look at them, since most labs do not judge the pictures themselves. `SHELL_DEAD`, `COMPOSITOR_DEAD`
or a `CRIT` count other than 0 for phosh means trouble. These are normal: about ten `CRIT` for phoc at the start (there is no
graphics chip), an assertion in `phoc_input_update_cursor_focus` when the lab ends, and app cards standing on their heads.

| Lab | What it goes through |
|---|---|
| `default` | windows, banner, full screen, an incoming call, portrait |
| `turns`, `turns-keyboard`, `turns-keyboard-right` | a full circle, with and without the keyboard |
| `keyboard-side`, `portrait-two-apps`, `fit-scale` | where the keyboard goes and what it does to apps |
| `move-button`, `move-button-two-apps` | the button that moves an app |
| `nav-bar-landscape`, `nav-bar-portrait-folded`, `nav-bar-cards` | the home bar |
| `fold-launcher`, `power-fold` | folding; the power button hit while folding |
| `double-tap` | Home tapped twice, with both screens, one, and in portrait |
| `home-comes-back` | from the overview to the launcher beside one app, and the app's card after 30 s |
| `pictures` | the pictures in the README |
| `call`, `speech` | an incoming call; the speech button (see its first lines) |

**The pictures in the README** come from the `pictures` lab, with a phone drawn around them by `scripts/lab/frame.ps1`. App cards stand on
their heads in the lab only. For the pictures a phoc was used that is right there and wrong on the phone: in `src/render.c`,
`WL_OUTPUT_TRANSFORM_FLIPPED_180` in the call that places a view is `WL_OUTPUT_TRANSFORM_NORMAL`. Give it with `LAB_PHOC=FILE`. Never
install it.

**The lab cannot show faults of the phone's own drawing.** It uses another renderer and has no real panels. Use it for layout
and side effects, and the check scripts in [INSTALLING.md](INSTALLING.md) for the rest.
