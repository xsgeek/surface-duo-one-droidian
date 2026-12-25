# Credits

**Ivan Verbovoy** made the Surface Duo port of Droidian,
[alghiffaryfa19/surfaceduo-droidian](https://github.com/alghiffaryfa19/surfaceduo-droidian). From it come:

- all patches in `base/`, unchanged, with their original author lines. They teach phoc, phosh and the keyboard that there
  is a hinge in the middle of the display; everything here depends on that
- `shell/sfduo-posture`, `shell/sfduo-fingerprint` and `shell/gtk.css.in`, which we changed
- parts of `docs/PATCHES.md`
- the kernel patches and settings in `kernel/`, which our kernel includes
- everything this repository needs and does not contain: firmware glue, sensors, install helpers

The port once carried a two-panel shell of its own, with a dock across both panels. It moved to a separate project,
item-shell, on 2026-09-29. Nothing of it is in here; `base/` is the set the port kept after that.

**Guido Günther** and the Phosh developers made [phosh, phoc and stevia](https://phosh.mobi). `patches/keyboard/0006`
and `0007` are Guido Günther's speech button from stevia 0.59, brought to the version Droidian ships.

**Jolla, Slava Monich and Marius Gripsgard** (UBports) wrote ofono-binder-plugin-ext-qti, which places calls over LTE.
`dadrickpistachio` found the fix in `patches/qti/0001`.

**The Droidian project** made the system all of this runs on, and packages these programs.

**The kernel** in `kernel/` is Microsoft's for the Surface Duo and Qualcomm's for the chip, on the 4.14 that the LineageOS developers maintain.

**Vosk** (Alpha Cephei) recognises the speech. It is not included.

Much of the code and documentation here was written with Claude, Anthropic's AI model.
