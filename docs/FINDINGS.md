# What we learned about this phone

Notes for whoever works on it next. Measured on one Surface Duo 1 in December 2026.

## The two panels

- They are one display of 2784x1800 to Linux: 1350 pixels, 84 of hinge, 1350. The right one, `DSI-2`, is on the camera side.
- **The hinge** reads 0 closed, 180 flat, about 356 to 358 back to back. The lid switch only knows "closed".
- **Brightness 0 is not off.** The kernel's `bl_power` only sets the brightness to 0 too. Microsoft's display service has a real
  switch for one panel:

  ```
  binder-call -d /dev/hwbinder 'vendor.surface.displaytopology@1.0::IDisplayTopology/default' 2 reply i32 i32   # read
  binder-call -d /dev/hwbinder 'vendor.surface.displaytopology@1.0::IDisplayTopology/default' 1 1 reply i32     # right only
  binder-call -d /dev/hwbinder 'vendor.surface.displaytopology@1.0::IDisplayTopology/default' 1 2 reply i32     # both
  ```

  0 is the left one only. `binder-call` exits with code 2 even when it worked.
- A setting sent while the display sleeps is taken, but does nothing until it is sent again after waking.
- **Never sleep with one panel powered off:** the next switch after waking then takes 12 to 15 seconds, and all drawing stands
  still. Power both first (phoc 0031): 0.2 seconds.

## Drawing (phoc on the Android renderer)

- **After a change of size nothing is drawn.** wlroots waits for a frame event that the hwcomposer backend sends only after a
  buffer or a transform (phoc 0029).
- **The driver drops what is outside the region it is told.** That region counts from the edge of the whole buffer. Named for
  the wrong panel, the picture was black (phoc 0030).
- **Named for nothing, small changes scramble the picture.** The graphics chip works in tiles of 416x304; the rest of a
  touched tile is lost. With one panel all of the buffer is drawn each time (phoc 0033).
- The renderer crashes when asked about a buffer that has no graphics surface behind it. One-screen mode uses the one real
  buffer throughout and only says that it is smaller.
- Screenshots read a later buffer than the one just drawn, which can be a few frames old. For some seconds after folding they
  are black.

**None of these faults can be seen in the lab.** Its renderer is another one.

## The shell

- **Test folding with fingers on the screen.** A bar dragged while folding made the shell build its bars anew was used after
  it was gone, and the compositor crashed (phoc 0023). All tests before that had folded an untouched phone.
- Two changes of size in quick succession made phosh rebuild its bars inside a rebuild and end (phosh 0021).
- Sound settings that still listened to phone streams after they were gone crashed the shell on the next call, once the
  display had been turned (phosh 0019).
- A window scaled down to fit was scaled again at every redraw, until it was gone (phoc 0025).
- Restart the shell with `stop`, wait, `start`. With `restart` the new session collides with the old one still ending.

## Sound in calls

Droidian's callaudiod 0.1.10 passes a null pointer to `strcmp()` when the source has no built-in microphone or headset port, which
is always so on the Duo. It crashed at every switch: 16 of 16 before `patches/callaudiod/0001`, none of 16 after.
