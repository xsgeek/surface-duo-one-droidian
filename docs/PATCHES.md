# The patches

Applied in order, `base/` first. `base/` is the work of Ivan Verbovoy for the Surface Duo port, unchanged; the descriptions are
mostly the port's too. Our own numbers go on where the port's end. The commits they apply to are in
[`scripts/sources.env`](../scripts/sources.env).

If a patch of ours is useful to one of these projects, please take it. None has been offered to them yet, or tried on their
current versions.

## phoc, the compositor

### Base

| Patch | What it does |
|---|---|
| [0001](../base/phoc/0001-view-keep-tiled-views-out-of-a-seam-in-the-middle-of.patch) | tiled views stay out of a seam in the middle of the output, named by `tiling-seam` in `phoc.ini` |
| [0002](../base/phoc/0002-view-centre-a-new-view-on-the-panel-touched-last-on-.patch) | a new view is centred on the panel touched last |
| [0003](../base/phoc/0003-layer-shell-effects-a-new-exclusive-height-on-a-drag.patch) | a new exclusive height on a draggable surface takes effect at once |
| [0004](../base/phoc/0004-view-a-window-on-a-panel-is-fitted-into-it-and-maxim.patch) | a window on a panel is fitted into it, and maximized means one panel |
| [0005](../base/phoc/0005-output-frame-done-goes-out-before-the-repaint-not-af.patch) | frame done goes out before the repaint, not after hwcomposer's swap |
| [0006](../base/phoc/0006-xdg-toplevel-a-tiled-window-is-put-at-its-tile-when-.patch) | a tiled window is put at its tile when its geometry moves |
| [0007](../base/phoc/0007-layer-shell-a-keyboard-on-one-panel-reserves-that-pa.patch) | a keyboard on one panel reserves only that panel's bottom |
| [0008](../base/phoc/0008-xdg-toplevel-on-a-display-with-a-seam-a-tiled-window.patch) | on a display with a seam a tiled window is tiled on all four edges |
| [0009](../base/phoc/0009-layout-transaction-a-layer-surface-acking-after-the-.patch) | a layer surface acking after the timeout is not an error |
| [0010](../base/phoc/0010-server-work-queued-for-the-Wayland-loop-s-idle-is-do.patch) | work queued for the Wayland loop's idle is done before GLib sleeps |
| [0011](../base/phoc/0011-view-a-window-scaled-to-fit-a-panel-reaches-past-its.patch) | a window scaled to fit a panel reaches past its edges (no line of wallpaper) |
| [0012](../base/phoc/0012-view-a-window-maximized-before-it-is-mapped-goes-to-.patch) | a window maximized before it is mapped goes to the panel touched last |
| [0013](../base/phoc/0013-layer-shell-the-folded-bars-pixel-on-each-panel-is-n.patch) | the pixel a folded bar keeps on its panel is not taken from windows |
| [0014](../base/phoc/0014-layer-shell-a-pixel-kept-by-a-surface-over-half-the-.patch) | the pixel a folded bar keeps on its panel is not taken from windows |
| [0015](../base/phoc/0015-desktop-a-maximized-window-hides-only-its-own-panel-.patch) | a maximized window hides only what is under it on its own panel, so a window on each panel shows both |
| [0016](../base/phoc/0016-phosh-private-a-thumbnail-is-offered-as-ARGB8888-the.patch) | a thumbnail is offered as ARGB8888, the format it is read as: asked of GL outside any context it was ABGR8888, which wl_shm here does not have, and the shell was dropped whenever the overview wanted a card's picture |
| [0017](../base/phoc/0017-layer-shell-effects-at-rest-the-margin-along-the-dra.patch) | at rest the margin along a drag is where the surface stands, folded or unfolded, whatever margins the client sends with its others |
| [0018](../base/phoc/0018-phosh-private-the-panels-windows-stand-on-are-said-t.patch) | the panels windows stand on are said to the shell (phosh_private version 8, `panels_taken`) |

### Ours

| Patch | What it does |
|---|---|
| [0019](../patches/phoc/0019-view-with-the-panels-stacked-a-window-has-one-of-the.patch) | turned a quarter, the panels are stacked: a window has the upper or the lower one, and stays on the physical panel it was on |
| [0020](../patches/phoc/0020-view-on-a-display-with-a-seam-fullscreen-is-one-pane.patch) | fullscreen is one panel; `fullscreen-span = true` in the output's section of `phoc.ini` gives it both |
| [0021](../patches/phoc/0021-view-scale-a-window-by-the-size-it-answered-with.patch) | a window is scaled by the size it answered with, not by the one it had before a resize |
| [0022](../patches/phoc/0022-output-the-mode-of-one-panel-shows-the-right-one-onl.patch) | one-screen mode: at the size of one panel the picture goes to the right one, the left is black and its touches are ignored |
| [0023](../patches/phoc/0023-cursor-let-go-of-a-surface-that-is-destroyed-while-d.patch) | a bar destroyed while a finger drags it is let go of, instead of crashing |
| [0024](../patches/phoc/0024-A-bar-along-the-bottom-that-is-placed-first-and-wind.patch) | the bar along the bottom is placed before all others and nothing is under it; windows can be minimized; the keyboard is above home |
| [0025](../patches/phoc/0025-view-a-window-scaled-to-fit-its-panel-stays-at-that-.patch) | a window scaled to fit its panel no longer shrinks at every frame, and is measured anew when the panel's free area changes |
| [0026](../patches/phoc/0026-xdg-toplevel-a-new-size-alone-is-waited-for-as-well.patch) | the answer to a new size is waited for even when the window does not move |
| [0027](../patches/phoc/0027-layer-shell-the-keyboard-is-on-the-panel-opposite-to.patch) | with the panels side by side the keyboard is on the one opposite to the window typed into, not always on the right; turned half round in one step, windows stay on their panels |
| [0028](../patches/phoc/0028-view-a-window-can-be-sent-to-the-other-panel-and-the.patch) | the shell can ask for the window in use to be moved to the other panel; with the panels stacked the keyboard stands on the lower window instead of squeezing it into what is left above |
| [0029](../patches/phoc/0029-output-keep-drawing-after-a-new-mode-with-the-androi.patch) | with the android renderer the display is drawn again after a new mode; folded to one panel it kept the old picture until it was turned or woken |
| [0030](../patches/phoc/0030-render-don-t-have-the-driver-drop-the-lit-panel-s-pi.patch) | what is drawn for one panel is no longer dropped by the graphics driver |
| [0031](../patches/phoc/0031-output-power-both-panels-before-going-to-sleep-folde.patch) | both panels are powered before going to sleep folded; without that the display service stands still for over ten seconds after waking |
| [0032](../patches/phoc/0032-output-screenshots-of-one-panel.patch) | screenshots of one panel are read from where that panel is in the buffer, instead of failing |
| [0033](../patches/phoc/0033-output-draw-all-of-the-buffer-while-one-panel-is-use.patch) | with one panel all of the buffer is drawn each time: the driver keeps nothing around a small change, and the picture was scrambled by a notification or the clock |

## phosh, the shell

### Base

| Patch | What it does |
|---|---|
| [0001](../base/phosh/0001-screen-saver-tell-logind-the-shell-came-up-locked.patch) | the shell tells logind it came up locked |
| [0002](../base/phosh/0002-wwan-call-LTE-LTE.patch) | LTE is called "LTE", not "4G" |
| [0003](../base/phosh/0003-home-commit-after-dropping-keyboard-interactivity.patch) | the home commits after dropping keyboard interactivity, so a window can take the focus |
| [0004](../base/phosh/0004-shell-a-full-height-cutout-is-a-seam-a-top-panel-per.patch) | a full-height cutout is a seam: a top bar and a shade per half |
| [0005](../base/phosh/0005-notification-banner-on-a-display-with-a-seam-on-the-.patch) | a notification banner drops in on the far half |
| [0006](../base/phosh/0006-overview-no-thumbnail-for-an-activity-nobody-can-see.patch) | no overview thumbnail for an activity nobody can see |
| [0007](../base/phosh/0007-background-cache-one-wallpaper-only-as-large-as-an-o.patch) | one cached wallpaper, only as large as an output needs |
| [0008](../base/phosh/0008-osd-on-a-display-with-a-seam-the-bubble-on-the-right.patch) | the volume bubble on the right panel |
| [0009](../base/phosh/0009-app-grid-a-tap-beside-the-search-entry-takes-its-foc.patch) | a tap beside the app grid's search entry takes its focus away |
| [0010](../base/phosh/0010-splash-on-a-display-with-a-seam-on-the-panel-the-app.patch) | the launch splash on the panel the app was launched from |
| [0011](../base/phosh/0011-app-grid-button-the-launch-position-is-on-the-output.patch) | the launch position is on the output, wherever the grid's window starts |
| [0012](../base/phosh/0012-home-on-a-display-with-a-seam-the-free-panel-beside-.patch) | the free panel beside a window is a desktop with the app grid |

### Ours

| Patch | What it does |
|---|---|
| [0013](../patches/phosh/0013-audio-settings-the-phone-volume-bar-is-a-PhoshChanne.patch) | the phone volume bar's template names the class that exists |
| [0014](../patches/phosh/0014-shell-a-display-with-a-seam-can-be-turned.patch) | the display can be turned: one bar and one shade with the panels stacked, the lock screen and the dialogs on one of them, and the layout for two halves again when turned back |
| [0015](../patches/phosh/0015-home-stop-listening-for-taken-panels-when-destroyed.patch) | a home that is destroyed stops listening for taken panels |
| [0016](../patches/phosh/0016-shell-recreate-home-with-the-bars-when-the-display-i.patch) | the display can be turned: one bar and one shade with the panels stacked, the lock screen and the dialogs on one of them, and the layout for two halves again when turned back |
| [0017](../patches/phosh/0017-lockscreen-name-the-call-page.patch) | the lock screen's call page has a name, so `gtk.css` keeps a call on a locked phone off the hinge |
| [0018](../patches/phosh/0018-shell-with-the-panels-stacked-the-clock-is-on-the-lo.patch) | with the panels stacked the lock screen's clock is on the lower one |
| [0019](../patches/phosh/0019-audio-settings-stop-listening-for-phone-streams-when.patch) | the sound settings stop listening for phone streams when destroyed (the shell crashed on a call after the display had been turned) |
| [0020](../patches/phosh/0020-polkit-auth-prompt-keep-what-was-typed-while-a-finge.patch) | a password prompt keeps what was typed while a finger was asked for (`fingerprint/`), and says that the last attempt failed when it asks again |
| [0021](../patches/phosh/0021-shell-a-display-can-shrink-to-one-panel-and-grow-bac.patch) | the display can shrink to one panel and grow back; bars are not rebuilt inside a rebuild |
| [0022](../patches/phosh/0022-A-bar-along-the-bottom-back-home-and-the-keyboard.patch) | the bar along the bottom: back (`XF86Back` to the window in use), home (all windows put away, the app grid alone) and the keyboard; pulled up it shows the overview. It replaces the home bar and the handle |
| [0023](../patches/phosh/0023-nav-bar-a-button-that-moves-the-active-window-to-the.patch) | a fourth button on that bar, with two panels in use: moves the window in use to the other one (needs phoc 0028) |
| [0024](../patches/phosh/0024-screen-saver-manager-ignore-the-power-button-while-t.patch) | the power button does not blank the display while the hinge turns and for a second after (`sfduo-posture`): the hand that folds hits it |
| [0025](../patches/phosh/0025-nav-bar-home-tapped-twice-shows-the-overview.patch) | the home button tapped twice shows the overview, like pulling the bar up; a single tap waits 250 ms for the second |
| [0026](../patches/phosh/0026-home-come-back-when-there-is-no-longer-a-reason-to-m.patch) | home no longer stays invisible, without icons, when the panels it was to cover change back while it fades (from the overview to the launcher beside one app) |
| [0027](../patches/phosh/0027-overview-keep-the-activity-of-an-app-that-has-a-wind.patch) | an app started from its icon keeps its card in the overview; it was removed after 30 s as if the app had not opened a window |

## phosh-osk-stevia, the keyboard

### Base

| Patch | What it does |
|---|---|
| [0001](../base/keyboard/0001-osk-take-one-panel-on-a-display-with-a-tiling-seam.patch) | the keyboard takes one panel on a display with a hinge |
| [0002](../base/keyboard/0002-osk-taller-key-rows-on-a-two-panel-display.patch) | taller keys on two panels |
| [0003](../base/keyboard/0003-osk-the-slide-runs-on-a-timer-of-its-own.patch) | the slide has a timer of its own |

### Ours

| Patch | What it does |
|---|---|
| [0004](../patches/keyboard/0004-osk-follow-a-display-with-a-seam-when-it-is-turned.patch) | follows the display when it is turned |
| [0005](../patches/keyboard/0005-osk-half-of-the-lower-panel-when-the-panels-are-stac.patch) | in portrait the keys take half of the lower panel; follows turns while hidden too |
| [0006](../patches/keyboard/0006-speech-input-Handle-speech-inpout-via-vosk-server.patch) | the speech button of stevia 0.59 (Guido Günther) |
| [0007](../patches/keyboard/0007-completion-bar-input-surface-the-speech-input-button.patch) | the speech button in the bar above the keys |
| [0008](../patches/keyboard/0008-speech-input-send-the-audio-from-the-main-thread-and.patch) | the button's audio is sent from the right thread |
| [0009](../patches/keyboard/0009-input-surface-on-a-single-panel-the-keyboard-takes-i.patch) | with one panel the keyboard is as on any phone |

## callaudiod, sound in calls

| Patch | What it does |
|---|---|
| [0001](../patches/callaudiod/0001-cad-pulse-don-t-crash-when-no-input-port-is-availabl.patch) | no crash when the source has no usable input port |

## The plugin for calls: ofono-binder-plugin-ext-qti

Why they are needed: [`../calling/README.md`](../calling/README.md).

| Patch | What it does |
|---|---|
| [0001](../patches/qti/0001-radio_ext-send-the-call-details-when-dialling.patch) | sends the call details when dialling; found by `dadrickpistachio` |
| [0002](../patches/qti/0002-ims-a-late-answer-must-not-reach-a-freed-request.patch) | a late answer no longer reaches a request that is already freed, which crashed ofono |
