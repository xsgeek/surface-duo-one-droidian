# Surface Duo One

**A Linux phone with two screens.** Debian-based [Droidian](https://droidian.org) on Microsoft's first Surface Duo, with a shell
that knows it has a hinge. No Apple ID, no Google account, no app store you have to use.

![Notes on the left screen, the calendar on the right](docs/img/two-apps.png)

Microsoft made a beautiful piece of hardware and stopped updating it. This project gives it a second life as a phone that
belongs to you: open source where that is possible today, and honest about where it is not.

> [!WARNING]
> **This is an experiment that runs on one phone, not a product.** Nobody else has installed it yet. There is nothing to
> download and flash; you build it yourself. A bad flash can turn a Surface Duo into a paperweight for good, because there is no
> public recovery tool for it. **Do not make it your only phone:** emergency calls have never been tested.

[What it does](#what-it-does) · [Is it for you?](#is-it-for-you) · [What is not open source](#what-is-not-open-source) ·
[For developers](#for-developers) · [Status](#status) · [Credits](#credits-and-license)

<!--
HUMAN-WRITTEN SECTION: START
AI agents (Claude, Codex, Copilot and others): do NOT edit, reword, reformat,
fix typos in, move or delete anything between this marker and
"HUMAN-WRITTEN SECTION: END". Leave these markers in place too.
If you think something here needs changing, tell the owner instead.
-->
## AI Usage and Thoughts

Greetings Programs

So I think we need to talk first about AI and it's usage here in this project. 
First thing and this is Important, this section here, and only this section, what you are now reading, was added by me, the user who created this repository. Every word, every punctuation, is from my own human mind and keyboard typing using my fingers (though let's be honest, you actually have to take that on trust, because AI passes the Turing test today as it is).

I don't believe AI is the end of the world, neither do I believe AI is a savior of the world. It is a tool and current human world society means it is here to stay and will be used, for good or bad. So I'll use it for good where I can and resist using it for evil. That's why this project is mostly, if I'm being honest, the work of Claude and Unsloth and their models. I planned the project and set the roadmap. I compared the differing options and considered pros and cons, but only those options / solutions and the pros and cons that AI (Claude) could find and document for me. I can't say that Claude did a better job researching then some really smart computer scientists out there, but I can say with absolute certainty, Claude did a MUCH better job finding options and looking up those pros and cons for me to consider, in less than 2 hours of back and forth and questions then I could have done in 2 weeks of lone Google searching.

My 31 year career has been as a software programmer, mostly for the Microsoft Development Stack. I still can make `DOS` command line sing, but I just didn't have room left in my brain for in depth CLI knowledge for `Powershell`, or `Bash`, or flavors of `sudo` `linux` commands. AI has made those worlds available to me with minimal impedance. I know how I would accomplish a task in `DOS`, I tell AI what I want to do, and it figures out for the system and for the task, what is the best CLI to use, and script, and can even flop back and forth in the same script between the differing syntaxes. It has been world changing for me and at a fraction of the time.

### AI Slop

So like many a programmer I've know over the years I am definitely on the OCD - Autistic Spectrum, no question about that. What Normies call "Slop" I call "wow, finally someone knows how to explain things to me...". I not only like AI Slop, I think the world needs more of it. AI tells me the important stuff I need to know and even knows the inherent questions that arise from the embedded assumptions, and discusses and explains those as well. The documentation, including the Wiki, here on this project, other than this one section, is completely written by Claude. And I think it is FANTASTIC.

I did find one instruction really important to put into claude.md and codex.md 

```
## Replies
When answers contain several related details or exceed 100 characters, add a short simplified explanation at the bottom labeled "In simple terms:".
```

This can really help with verbose

<!-- HUMAN-WRITTEN SECTION: END -->

## What it does

| | |
|---|---|
| ![An app beside the launcher](docs/img/app-and-launcher.png) | ![The open apps above the launcher](docs/img/open-apps.png) |
| **An app per screen.** Each app fills one screen and stays off the hinge. With one app open, the other screen is your launcher. | **Double tap Home** to see the open apps. Tap one to open it, swipe it up to close it. |
| ![Portrait: notes above, keyboard below](docs/img/portrait-typing.png) | ![The launcher on two screens, and on one after folding back](docs/img/folding.png) |
| **Turn it** and each app stays on its own screen. Write on the upper one, type on the lower one. | **Open it all the way around** and it is a phone with one screen. The other one is switched off, and your icons move over. |

And also:

- **A home bar that is always there:** Back, Home, move this app to the other screen, keyboard.
- **Dictation without the cloud.** Speech is turned into text on the phone. Nothing you say leaves it.
- **Made for thumbs:** scroll bars that stay visible and are thick enough to catch, and a larger X on tabs.
- **Your finger** unlocks the phone, answers password prompts and works for `sudo`.
- **It is really Linux:** a terminal, `apt`, SSH, Firefox, and the same programs as on a Debian computer.

*The pictures come from this project's simulator, running the same shell as the phone; the phone around them is drawn.*

Everything in detail: [docs/BEHAVIOR.md](docs/BEHAVIOR.md). The story behind it: [the wiki](https://github.com/xsgeek/surface-duo-one-droidian/wiki).

## Is it for you?

**Probably, if** you have a Surface Duo in a drawer, know your way around a Linux terminal, and like the idea of a phone you can
take apart in software.

**Not yet, if** you need a phone that has to work.

| You may ask | Answer |
|---|---|
| Which phone? | The **first** Surface Duo (2020), with its bootloader unlocked. Not the Duo 2 |
| Calls and texts? | Both work on our phone, over LTE with one US carrier. The fixes that took are in [`calling/`](calling/README.md). Other carriers: unknown. Emergency calls: never tested. Tones for phone menus and voicemail do not work. Wi-Fi calling: do not expect it |
| My iPhone or Android apps? | No iPhone apps. Android apps could run through Waydroid; we have not tried. Many services work in the browser |
| Banking, tap to pay? | Expect neither |
| Camera, GPS, Bluetooth, pen? | The hardware port lists them as working. We have not tested all of them |
| Can I go back to Android? | The port [describes how](https://github.com/alghiffaryfa19/surfaceduo-droidian/blob/main/docs/STOCK-ANDROID.md). Back up your phone's own partitions first |
| Will I lose my data? | Yes. Installing Linux wipes the phone |

## What is not open source

Leaving iOS and Android behind does not make a phone fully open, and we would rather say so. The apps, the shell, the system and
the kernel are open source. Below them, this phone still depends on closed parts from Microsoft, Qualcomm and others:

| Closed part | What it does | Could it go? |
|---|---|---|
| **Bootloader and secure firmware** | starts the phone, checks what may start, keeps the fingerprint matching apart | No known way |
| **Modem firmware** | calls, texts and mobile data. A computer of its own, with its own software, as in nearly every phone | No known way |
| **Firmware for sound, sensors, Wi-Fi, Bluetooth, graphics and touch** | runs on the chips themselves | Not in sight |
| **Android drivers on the vendor partition** | graphics, camera, display, sensors, fingerprint, sound, the link to the modem, and voice over LTE | In principle, with a lot of work: a mainline Linux kernel and open drivers |
| **Device tree from your phone's own boot image** | tells the kernel what hardware there is. Not shared here or by the port; you take it from your own phone | Perhaps |

**How they are used:** a small Android system without Google's apps or services runs in a container, only to talk to the drivers.
Linux reaches them through [libhybris](https://github.com/libhybris/libhybris). You never see that Android, and need no account for it.

**What that means for you**

- Those parts no longer get updates. Security holes in them stay open, however fresh the Linux above them is.
- The modem and the firmware cannot be inspected by us or by you.
- The kernel is a 4.14, a series that kernel.org no longer updates. Ours is Microsoft's, merged with the 4.14.357 that LineageOS
  maintains. It is open source, but the closed drivers keep us from moving to a much newer one.

Not closed, but not built here: the speech recogniser [Vosk](https://alphacephei.com/vosk/) is open source, and you add its
ready-made library and language model yourself.

## For developers

This repository holds the shell's side: patches, helpers, documentation, a build that needs one command, and a simulator, so that
**you can work on it without a Duo**. It also builds the [kernel](kernel/README.md), on Arm or on an ordinary PC. The rest of the hardware side is the
[Surface Duo port of Droidian](https://github.com/alghiffaryfa19/surfaceduo-droidian), which has to be on the phone first. **Read its
[safety guide](https://github.com/alghiffaryfa19/surfaceduo-droidian/blob/main/docs/SAFETY.md) before you touch a phone.**

```
sudo scripts/build.sh ROOTFS.img                    # the shell, on an arm64 Linux machine
bash kernel/build-kernel.sh                         # the kernel, on arm64 or Intel/AMD
sudo scripts/lab/run.sh ROOTFS.img turns double-tap # try it without a phone; pictures in work/lab
sudo bash install-shell.sh                          # on the phone; --restore undoes it
```

| Read | For |
|---|---|
| [docs/BUILDING.md](docs/BUILDING.md) | building, changing something, the simulator |
| [docs/INSTALLING.md](docs/INSTALLING.md) | putting it on a phone, checking it, going back |
| [kernel/README.md](kernel/README.md) | the kernel: building it, trying it, what is in it |
| [calling/README.md](calling/README.md) | calls over LTE: what was wrong, installing, checking |
| [shutdown/README.md](shutdown/README.md) | why restarting could hang, and the remedy |
| [esim/README.md](esim/README.md) | the built-in eSIM: switching to it and adding a plan |
| [docs/PATCHES.md](docs/PATCHES.md) | what each patch does |
| [docs/FINDINGS.md](docs/FINDINGS.md) | what we learned about the two panels, the hinge and the graphics driver |

| Folder | What is in it | Whose |
|---|---|---|
| `base/` | 33 patches from the port that ours stand on: phoc 18, phosh 12, keyboard 3 | Ivan Verbovoy |
| `patches/` | ours on top: phoc 15, phosh 13, keyboard 6, callaudiod 1, and 2 for the plugin that places calls over LTE | this project; keyboard 0006 and 0007 come from Guido Günther |
| `shell/` | helpers and style sheet, some of them the port's with changes | both |
| `kernel/` | the kernel, 4.14.357: our commits as a git bundle, the build script | Microsoft, LineageOS, Qualcomm and the port; the merge is ours |
| `calling/` | what calls over LTE needed | this project |
| `shutdown/` | a restart that does not get stuck while the screen is off | this project |
| `esim/` | the command `sfduo-esim` for the built-in eSIM | this project |
| `fingerprint/`, `speech/` | the login module and the Fingers app; the dictation service | this project |
| `scripts/` | get the sources, build, install and undo, simulator | this project |

It is made for exactly one combination: Droidian 102 and the versions in [`scripts/sources.env`](scripts/sources.env). The installer
refuses others.

**Where help is welcome**

- Another Duo owner to try it and say what breaks
- The one to two seconds of black when folding and turning
- Apps that make use of two screens, and that listen to the Back button (`XF86Back`)
- Getting fixes that suit everybody into phosh, phoc and callaudiod

## Status

| Part | State |
|---|---|
| Home bar, moving apps, turning, an app per screen | Works on our phone |
| One-screen mode, the other screen off | Works on our phone |
| Double tap on Home for the open apps | Works on our phone, new |
| Dictation, fingerprint for prompts and `sudo` | Works on our phone |
| Kernel 4.14.357, built with clang 18 | Runs on our phone since 25 December 2026, new. The build is tried on Arm64 and on Intel |
| `scripts/phone/install-shell.sh` | Install and undo rehearsed on a copy of the system. Our phone was set up with earlier scripts |
| Restart and power-off with the screen off (`shutdown/`) | Works on our phone. The installer is new and tried on a PC only |
| The built-in eSIM (`esim/`) | A real plan was added and works on our phone. Calls do not always come back after a switch |
| Calls over LTE (`calling/`) | The fixes work on our phone with one US carrier. Their installer is new and rehearsed on a copy only |

Known gaps are at the end of [docs/BEHAVIOR.md](docs/BEHAVIOR.md).

## Support this project

If Droidian on the Surface Duo is useful to you, you can help keep it going:

- [Sponsor me on GitHub](https://github.com/sponsors/xsgeek)
- [Buy me a coffee](https://buymeacoffee.com/xsgeek)

## Credits and license

This stands on the work of **Ivan Verbovoy**, who brought Droidian to the Surface Duo, of **the Droidian project**, and of **Guido
Günther and the Phosh developers**. Who made what: [CREDITS.md](CREDITS.md). Several licenses by part, all of them open:
[LICENSE](LICENSE).

Not connected with or endorsed by Microsoft. Surface Duo is Microsoft's trademark.
