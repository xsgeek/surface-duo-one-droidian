# The built-in eSIM

The first Surface Duo has a SIM tray and an eSIM chip. (Not the ones locked to AT&T, says
[Microsoft](https://support.microsoft.com/surface/surface-duo-1st-gen-features-and-specs-13f2bba9-2b5d-8802-b021-abf26539eef8).)
Droidian knows only the tray. The command `sfduo-esim` adds the other half.

**Still being tested.** One real plan, from a carrier that uses AT&T's network, was added; calls with sound, texts and mobile data work. After switching, calls do
not always come back until the phone is restarted. Many activation codes work only once, so do not start with the plan for your main number.

## Use it

```
sudo sfduo-esim status           what is in use now
sudo sfduo-esim add              add a plan; asks for the code
sudo sfduo-esim use esim         switch to the plan on the eSIM
sudo sfduo-esim use card         switch back to the SIM card
sudo sfduo-esim list             read the plans from the chip
```

- **One at a time.** The modem uses the SIM card or the eSIM, not both. After a switch calls can be back in 20 seconds, or only after a restart of the phone.
- **Adding needs Wi-Fi.** Paste the activation code (`LPA:1$...`) when it asks, or give it the path of a picture with the QR code.
  It shows the plan it found and asks before it adds it. The plan is not in use until you switch to it.
- **No network with a new plan?** Look up the carrier's APN and give it once: `sudo sfduo-esim use esim 1 --apn NAME`. It is remembered.
- **More than one plan:** `use esim 2`, a part of the name, or the last four digits.
- If the carrier wants to know the phone's IMEI, use `add --imei`. Without it a stand-in number is sent. `add --confirm` asks for a
  confirmation code, if the carrier gave you one.
- `status` shows the plans as they were last read. `list` reads them again, and that interrupts calls and mobile data.
- There is no command to delete a plan yet.

If a step fails, the phone goes back to what was in use before.

## Install

On the phone, from a copy of this repository. It gets `lpac` and `libqmi-utils` from Droidian's package sources, and refuses if that
would change other packages.

```
sudo bash esim/install-esim.sh
sudo bash esim/install-esim.sh check
sudo bash esim/install-esim.sh --restore    # removes it; the plans stay on the chip
```

## How it works, and what we ran into

`qmicli` tells the modem which of its two slots to use, and [lpac](https://github.com/estkme-group/lpac) talks to the chip, both
straight to the modem over QRTR.

- **After the switch the eSIM is slot 1.** The modem counts the slot in use as its first. `lpac` asked for slot 2 gets `NotSupported`.
- **A plan that was turned on is not seen** until the card is switched off and on once.
- **ModemManager's stand-in crashes** when a card disappears under it, so it is stopped meanwhile. With the screen off it then did not
  start again, because of the power saver described in [shutdown/README.md](../shutdown/README.md). The command sets the normal speed first.
- **The wrong APN can mean no network at all,** not just no mobile data. NetworkManager uses the usual APN of the network, and that ends up
  in the modem's registration. AT&T refused our plan until it got its own. With `--apn` the plan gets a connection of its own in NetworkManager.
- **Calls** sometimes stay away after a switch. The command turns the radio off and on, which helps only sometimes. A restart did help.

## What has been tested

- On our phone, with an AT&T SIM card in the tray and the screen off: three times to the chip and back, 20 to 23 seconds until calls and
  data were ready again. Later rounds were less reliable.
- To a test plan and back. The phone read it like a normal SIM, and the network refused it, as it should.
- The QR reader with codes we made ourselves and with a carrier's real one.
- On a PC with a pretend modem: `sudo python3 esim/test/test.py`. That includes adding a plan, a refused code, a broken download, Ctrl+C
  and a closed terminal.
- A restart with the plan in use and no card in the tray: the phone stayed on the eSIM, and network, calls and data were ready within 36 seconds.
