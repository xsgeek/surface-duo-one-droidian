# How it behaves

"Landscape" is the phone open like a book, the screens side by side. "Portrait" is turned a quarter, one screen above the
other. Sizes are in the shell's units; at the port's scale of 2, one unit is two pixels.

## The home bar

A black bar along the bottom, 30 units high, across both screens. It is always visible and nothing is ever under it: apps,
launcher and keyboard get the area above. On the lock screen it is covered. From left to right:

| Button | What it does |
|---|---|
| Back | sends the key `XF86Back` to the app in use. An app has to handle that key |
| Home (square) | puts all apps away and shows the launcher. Apps come back from their icon or their card. **Tapped twice** it shows the open apps as cards above the launcher: tap one to open it, swipe it up to close it. A single tap waits a quarter of a second for the second one |
| Move (arrows) | moves the app in use to the other screen: left and right in landscape, up and down in portrait. Dimmed when no app is in use, and not there with one screen |
| Keyboard (up or down) | shows or hides the keyboard, and says which |

- With four buttons none of them is on the hinge.
- Pulling the bar up shows the open apps too, but now and then the app gets the swipe. The double tap is dependable.
- An app moved onto a screen that already has one covers it. Moving again uncovers it.
- Full-screen apps are not moved.

## Turning the phone

1. **An app belongs to a physical screen.** Turning never changes which.
2. **In landscape** each app fills its own screen, minus the bars and the keyboard.
3. **In portrait** each app fills its own screen, one above the other. Nothing is stretched across the hinge.

   | Turned from landscape with `A B` | What you see |
   |---|---|
   | a quarter clockwise | A above B |
   | half way round | `B A` |
   | a quarter counterclockwise | B above A |

4. **Full screen** means one screen. `fullscreen-span = true` in the output's section of `phoc.ini` gives it both.

## The keyboard

- **Landscape:** on the screen opposite the app you type in. With apps on both screens it changes sides when you tap the
  other one. For the launcher it is on the right.
- **Portrait:** at the bottom of the lower screen, half its height. It covers the app there instead of squeezing it; the
  move button brings that app up.
- **One screen:** as on any phone.
- **Speech button:** dictation without the internet. It is hidden while the service is not installed.

## One screen

Open the phone all the way around until the screens are back to back.

- **Past 220 degrees** only the right screen, the camera side, is used. **Below 210** both are back. The gap keeps it from
  flickering when the phone rests near the edge.
- The left screen is powered off, not just dark, and touches on it are ignored.
- The launcher is laid out for the one screen, and turning works as on any phone.
- Apps from the left screen show on the right one and go back to the left when you open the phone. An app started
  meanwhile stays on the right.
- The power button does nothing while the hinge turns and for a second after, because the hand that folds hits it. Waking
  the phone and the long press work as always.
- If the helper or the hinge service stops, both screens come back.

## Touch sizes

In GTK 4 apps the scroll bar is always visible and 16 units thick (it was 3, and hid itself), and the X on a tab in GNOME's
standard tab bar is 40 units wide and high (it was 24). GTK 3 apps show the scroll bar at most, at its usual size. Firefox and
other apps that draw their own controls are not changed. For your own sizes, replace the link `~/.config/gtk-4.0/gtk.css` with a
file; [`../shell/gtk4.css`](../shell/gtk4.css) is a start. Apps read it when they start.

## Finger and password

The lock screen takes a finger through the port. In addition, a finger answers on-screen password prompts and, if you turn
it on, `sudo`. After 10 seconds or three wrong fingers the password is asked for. The Fingers app adds and removes fingers,
after the password. What it can and cannot protect against: [`../fingerprint/README.md`](../fingerprint/README.md).

## Known gaps

- Folding, opening and turning show one to two seconds of black.
- A full-screen app in portrait with the keyboard up, then folded, can end about 18 units too high.
- Sometimes the launcher is laid out too wide beside an app that has just opened on the right. Cause not known.
- The order of apps after folding with one on each screen is not settled.
