# Wi-Fi calling: what has been tried

**It does not work yet.** This page keeps track of every path we have tried to get calls over Wi-Fi on the first Surface Duo,
what worked on each, what didn't, and where each one ended. It is a record, not a how-to. Last updated 2027-01-02.

Why we want it: LTE is weak indoors where this phone lives. Texts get through, calls drop, and the Wi-Fi is good.

Left out on purpose: the carrier, the lines, addresses and logs. The test scripts are not in this repository yet, they still
carry details of our own phone.

> **Emergency calls have never been tested, on any path. Do not rely on this phone for them.**

## Where each path stands

| Path | State | Where it ended |
|---|---|---|
| 1. Android's own tunnel, on a newer Android system | Closed | The tunnel came up, but the only program that can make calls sits in the modem and cannot use a tunnel built by Android |
| 2. Through the modem, on Droidian (the way stock does it) | Open, closest so far | Everything on our side works: the tunnel, traffic both ways, real signalling. The modem's calling software never tries to register over Wi-Fi, not even with LTE gone, while its data side moves to the tunnel by itself. The carrier profile's own handover rules looked like the reason and are not, or not alone. A changed profile cannot be loaded: the modem checks the signature |
| 3. Tunnel from Linux, around the modem | Open, stuck | The carrier's gateway answers us and asks the SIM its question. ofono cannot get the SIM's answer on this phone. That is a known fault in one library, with a fix that is not released yet |
| Not tried | | The modem's own debug messages, stock Android with this SIM, calling software on the Linux side, another network, a small home cell, call forwarding, a signal booster |

## How Wi-Fi calling works on this phone

On stock Android almost all of it is closed Qualcomm software, and all of it is still on the phone under Droidian.

- **The modem builds the tunnel to the carrier itself** (the stock vendor calls this "legacy" mode). It also registers for calls
  and carries the sound. Android never sees inside.
- **Android only handed it a few things:** that Wi-Fi is up and good (through an app called CneApp and the helper `cnd`), a
  way out for the modem's packets (through `netmgrd` and Android's network service, netd), the Wi-Fi calling switch, and the
  data connection for calls.
- **Droidian hands it none of these.** That is the whole job of path 2.
- Newer Android dropped this mode (in Android 14). It builds the tunnel itself and needs a vendor interface this phone does
  not have. That is what ended path 1.

## Path 1: Android's own tunnel, on a newer Android system

Before Droidian. Closed.

**What was tried**
- A generic Android 16 system on the phone's stock vendor, with Wi-Fi calling switched on in the carrier settings by hand.
- Then Microsoft's own calling app from stock put into that system, with the libraries and permissions it needs.

**What worked**
- Android's tunnel to the carrier's gateway came up, with an address for calls and the carrier's call servers.
- Microsoft's calling app started and reported itself ready, with no permission errors left.

**What didn't**
- No registration for calls, and every call failed at once.

**Where it ended**
- The only program on this phone that can make a call is Qualcomm's, inside the modem. It cannot use a tunnel that Android
  built. Android, from version 14 on, cannot ask the modem to build one. The two halves do not fit, and nothing on our side
  changes that.
- Two ideas were left untried: build that Android again with the old mode put back, or use an open calling app for Android
  (unmaintained when we looked). We went to Droidian instead, because calls over LTE came first.

## Path 2: Through the modem, on Droidian

The way stock does it: hand the modem what Android handed it, and let it do the rest. Open. A forced handover to Wi-Fi
works and signalling passes. The modem does not register for calls there, and we now think we know why.

**What was tried, in order**

| Step | What we did | What came back |
|---|---|---|
| 1 | Newer radio plugins for ofono that know about Wi-Fi calling, and the modem's Wi-Fi calling switch turned on | The switch reads back as on. Calls over LTE still work, with sound |
| 2 | A stand-in for Android's netd, so `netmgrd` can set up the way out for the modem's packets | `netmgrd` uses it. Started before the stand-in, `netmgrd` crashes when the modem wants Wi-Fi |
| 3 | Told the modem directly that Wi-Fi is there | It took that in within seconds and looked up the carrier's gateway. Then it kept calls on LTE |
| 4 | Told it through `cnd` instead, the way CneApp did | The same, with more of stock's messages sent on our behalf. Still LTE |
| 5 | Set the preference to "Wi-Fi only", with weak LTE | The setting reads back as taken. Still LTE |
| 6 | Mobile radio off, Wi-Fi on (airplane mode with Wi-Fi) | Nothing. The radio software switches registration for calls off together with the radio |
| 7 | Radio back on while Wi-Fi is announced | Before it finds LTE, the modem starts the key exchange with the gateway |
| 8 | The same, watching every packet of the key exchange | The gateway accepts the SIM, the kernel gets the keys, and packets flow both ways through the tunnel. It carries mobile data |
| 9 | Opened ofono's data connection for calls (type `ims`), which stock always held, and answered `cnd`'s request for it as CneApp did | It opens over LTE, with the carrier's call servers. `cnd` takes our answer |
| 10 | Tried to keep LTE away for longer with a "3G only" setting in ofono | LTE was back in seconds. The setting does not do that here |
| 11 | Asked the carrier, and read the modem's calling switches by name | The line is set up for Wi-Fi calling. In the modem, voice over LTE, voice over Wi-Fi, registration and texts are all switched on |
| 12 | Took LTE out of the modem's allowed network modes for a few minutes (`qmicli`), and put it back | That keeps LTE away for as long as we want. The tunnel for mobile data comes up on the first try |
| 13 | In that state, asked for the calls connection ourselves | Refused at once as "call throttled", for IPv4 and for IPv6, without a word to the gateway. The modem's own throttle list is empty |
| 14 | Found the override: a message to the modem's data service that sets the preferred system for one connection (QMI data system service, message `0x0029`: cellular, Wi-Fi, or Wi-Fi tunnel) | The modem takes it, and its status for the calls connection changes at once |
| 15 | With LTE on, Wi-Fi announced and the calls connection open: override set to "Wi-Fi tunnel" for the calls connection | **Within a second the modem does a key exchange for the calls connection and the gateway accepts it. ofono's plugin logs "IMS registered over wlan" and a finished handover from LTE to Wi-Fi.** Override taken away: handed back to LTE |
| 16 | Answered the modem's question about Wi-Fi quality, which it now asks | Accepted. No change |
| 17 | Took LTE away as well during the override | The modem reports "registered over WLAN" and sends signalling into the tunnel. None of it left the phone |
| 18 | Gave the modem's IPv6 packets a route of their own. The calls connection is IPv6, our Wi-Fi has none, and the kernel dropped them before the tunnel rules applied. Stock has a dummy interface for this | **Signalling passes through the calls tunnel in both directions.** But 15 seconds after LTE is gone the modem signs off and drops the tunnel |
| 19 | Switched on the logs of the radio software and the calling helpers (`persist.vendor.radio.adb_log_on`, `persist.vendor.ims.disableADBLogs`) | The modem's own report after the handover, service by service: **texts enabled and registered on Wi-Fi, video the same, voice disabled and not registered** |
| 20 | Every possible value for the Wi-Fi quality answer, with the modem's own profile numbers. The Wi-Fi country code in capitals | No change |
| 21 | Read the modem's table of which services may register on which kind of network (IMS policy manager settings), and tried to write it with the second row set like the LTE row | The second row lacks two service bits that the LTE row has. The carrier profile in the stock image has the same table. **The modem refuses the write**, even with the table unchanged |
| 22 | Found out why `netmgrd` kept crashing in some test runs | With the screen off, Droidian's power saver slows a kernel housekeeping step (RCU) to about 3 seconds. `netmgrd` gives each of its start-up firewall commands 2 seconds, so a `netmgrd` started then is half set up, and crashes at the first tunnel link. Set normal speed before starting it, and check it before a run |
| 23 | During a forced handover: preference "Wi-Fi only", then the voice-over-Wi-Fi switch off and on | Voice stays out of service on Wi-Fi. Writing the normal preference back sends the modem to LTE at once, override or not |
| 24 | Sent the radio message stock uses to switch a service on for one kind of network (`setServiceStatus`, voice, Wi-Fi tunnel), by hand | It turns the same modem switch we had already set another way. No change. Stock's own log has this message only with Wi-Fi calling switched off, so that log cannot show what stock does with it on |
| 25 | Read the modem's whole answer about its calling settings. One field is a mask of services, and it can be written | Every value is taken. No change with any |
| 26 | Recorded the modem's own packets on its tunnel links, before the phone wraps them | **With LTE on, nothing but the key exchange goes through.** "Registered over Wi-Fi" after a forced handover is the LTE registration carried along, not a new one. An unregister, asked for by hand, does go through the tunnel and is answered (encrypted by the carrier, so only sizes can be seen). A register after it: nothing is sent |
| 27 | The same with LTE taken away | The modem drops its connections, builds a new tunnel within 3 seconds, and then sends nothing into it for minutes. Calls come back by themselves once LTE is allowed again |
| 28 | Compared the table of step 21 across all carrier profiles stored on the phone (about 140, not the ten we had looked at) | **The reduced second row is in the profiles of carriers with working Wi-Fi calling too.** It is probably the row for older networks, and not about Wi-Fi. The table is not the reason |
| 29 | Compared everything Wi-Fi related in our carrier's profile with the others | **Our carrier's profile has handover rules of its own,** a plain text file in the profile (`/ims/imshandoverconfig`): calls live on one kind of network at a time, they stay on LTE until LTE is worse than about -125 dBm (or a very low signal-to-noise value), and return above about -118 dBm. Most other profiles have only the defaults, where the user's preference decides. The modem firmware knows every setting in that file by name |
| 30 | Checked that against public sources | The carrier says itself that Wi-Fi calling is used only where the cellular signal is weak or missing, with no "prefer Wi-Fi" choice. Owners reported Wi-Fi calling working on this phone under stock on this network. A project for the second Duo reports our symptom on the same network: registered over Wi-Fi, voice stays on LTE while LTE is strong |
| 31 | Airplane mode with Wi-Fi on, asking for registration by hand | Not a fair test: the radio software holds such requests back until the radio is on again. Nothing happened |
| 32 | Looked at why calls sometimes do not register again after a test | **A hole in our own set-up.** After `netmgrd` is replaced, a registration that exists survives, but a fresh one needs the phone-side calling link to come up and get its address, and that mostly failed: `netmgrd` waited two minutes and gave up. So steps 26 and 27 had tested a registration carried along, never a fresh one |
| 33 | Found the reason, after a restart, by watching the links step by step | **NetworkManager's leftovers on a reused link.** On the link it uses for mobile data it switches off the kernel's own link address (`addr_gen_mode` 1) and router announcements (`accept_ra` 0). After `netmgrd` is replaced the links are dealt out anew, and a link with those leftovers cannot get its address when it is used for calls. Fix: new `netmgrd`, wait for mobile data, restart the two calling helpers, radio off, put both values back on all `rmnet_data` links (0 and 2), radio on. **Calls then register within 15 to 25 seconds, with the netd stand-in running too.** A phone restart had only helped because it put every link back |
| 34 | Step 27 again with that set-up: fresh helpers, a fresh registration, stand-in on, then LTE taken away | The same: a new tunnel within seconds, and nothing sent into it for three minutes. So that result stands, and it is a valid one now: with LTE switched off in the modem's settings, the modem does not try to register over Wi-Fi |
| 35 | Tried to load a copy of the carrier profile with only the handover thresholds changed, beside the original (the modem's profile store, QMI service "PDC") | **Refused.** Every piece of the file was taken, and at the last one the modem answered "authentication failed". The same for the unsigned twin file the vendor image ships beside each profile. So this modem checks a profile's signature, not only its checksums. `qmicli` could not be used for this at all: it crashes as soon as it opens the modem for a profile command, so we sent the messages ourselves |
| 36 | The foil test, with no override: kitchen foil around the phone until LTE read -126 to -128 dBm (past the profile's -125) with Wi-Fi still at -60 dBm, then more foil until LTE was gone | **Two minutes past the line the modem did not move calls.** When LTE dropped out it built a tunnel by itself within ten seconds and moved **mobile data** to it, but not calls: no question about Wi-Fi quality, nothing sent for calls. With LTE gone we then added "Wi-Fi only", the override and a register request by hand: still nothing for calls |

**What worked**
- Everything on our side of the tunnel: the lookup, the key exchange, the SIM check, the keys in the kernel, and traffic in
  both directions, for mobile data and for call signalling.
- **The forced handover.** With the override the modem moves its calling connection to Wi-Fi while LTE stays on, and moves
  it back when the override is taken away.
- A dependable way to keep LTE away for a test, a way to read the modem's throttle list, the modem's own logs, a check
  that `netmgrd` is healthy, and a recorder for the modem's own packets.

**What didn't**
- **Registering for calls over Wi-Fi.** The modem never tries. After a forced handover it reports voice as out of service
  on Wi-Fi and sends nothing into the tunnel. With LTE gone it builds a new tunnel and stays silent.
- Every switch we can reach from outside: the preference, the voice-over-Wi-Fi switch, stock's own message for it, the
  service mask, the Wi-Fi quality answers, the country code.
- Without the override nothing moves the calling connection: not the preference, not our weak signal, not even LTE being
  switched off. Mobile data then goes through the gateway instead, which looks like success and is not.
- Changing the modem's table of services over QMI. It can be read, not written.

**Where it stands**
- **The carrier's handover rules are not what holds calls back, or not alone** (step 36). Our LTE indoors is about -111 to
  -123 dBm, better than the -125 dBm the profile asks for, and that had looked like the whole answer. But pushed past that
  line, and with LTE gone altogether, the modem still does not start a registration for calls over Wi-Fi.
- **The modem's data side uses the tunnel readily; its calling side never does.** In every state we can make (LTE fine,
  weak, gone; with and without the override; "Wi-Fi only"; a fresh set-up) nothing is ever sent for calls. What the calling
  side is waiting for, we do not know.
- **A changed carrier profile is not possible on this phone** (step 35): the modem wants the maker's signature.
- **What could still tell us something:**
  1. The modem's own debug messages, read through the diagnostic port while it decides. They would say why.
  2. Stock Android with the same SIM and Wi-Fi calling on, with the radio log running: does it register, and what does
     stock send that we do not?
  3. Another genuine profile from the store, chosen by hand for a test: the general one has no carrier rules at all. It
     may not register on this network in the first place.
  4. Writing the one handover file through the diagnostic port. Others report an error on this very file, and step 36
     makes it less likely to be the cause.
- **Other firmware is not a way out.** The modem is part of the chip. Another maker's firmware for the same chip will not
  load, because each maker's images are signed for its own phones. The second Duo has a different chip. This phone runs
  Microsoft's last firmware.
- For daily use, once calls register over Wi-Fi: a service that announces Wi-Fi to the modem as it comes and goes, the
  netd stand-in handling the LTE calling link too, and `netmgrd` started at normal kernel speed.

## Path 3: Tunnel from Linux, around the modem

Build the tunnel ourselves from Linux, with the SIM answering the carrier's question through ofono. Calls would then need
calling software on the Linux side too, which we have not started. Open, but stuck.

**What was tried**
- An open tunnel client in Python ([SWu-IKEv2](https://github.com/fasferraz/SWu-IKEv2), GPL-3.0), changed for one test: it
  asks ofono for the SIM's identity and answer, offers the gateway one proposal, and stops after the gateway's answer. No
  tunnel device, no routes.
- Two tries on a spare line (the calls connection, then the data connection) and one on the main line. Both lines are on
  the same network.

**What worked**
- The key exchange from Linux. The gateway's answers can be read in the clear, which the modem never lets us do.
- **The spare line was refused outright**, with the standard error 9000 (this line may not use Wi-Fi access), for the calls
  connection and for the data connection alike. So that line has no Wi-Fi calling, whatever the phone does.
- **The main line was not refused.** The gateway sent the question for the SIM, for the calls connection.

**What didn't**
- ofono could not get the SIM's answer (`UmtsAuthenticate` gives "Operation failed"), so the exchange stopped there and the
  gateway gave up after 20 seconds. A fault like this is reported for this kind of radio library
  ([libgbinder-radio issue 44](https://github.com/mer-hybris/libgbinder-radio/issues/44)). We have not checked that it is
  the same one.

**Where it stands**
- Stuck at the SIM step. Until the SIM answers, we do not know whether the gateway lets the main line in for calls.
- The issue linked above describes our symptom exactly and carries a fix that its reporter tested. It is not in a
  release yet. Two ways on from here: build that library with the fix, or ask the SIM directly over QMI (open a logical
  channel and send the question as a raw command), which `qmicli` can do.
- After that comes the bigger half: registering for calls from Linux with the SIM's own calling identity, and carrying the
  sound. Others have done it on other phones. Nobody has on this one.

## Not tried

- **The modem's own debug messages and stock Android with this SIM** (path 2, "What could still tell us something").
- **Calling software on the Linux side** (the second half of path 3). Others have registered and made calls this way on
  European networks ([Ubtouch-Vowifi](https://github.com/jerom311/Ubtouch-Vowifi),
  [asterisk-ims](https://github.com/ddimension/asterisk-ims)). We found nobody who has on our network.
- **Another network for the line.** The profiles on the phone for some other networks have no handover rules of their
  own, so the "prefer Wi-Fi" setting should decide there. Untested.
- **A small home cell or a signal booster.** No Wi-Fi calling, but they would fix the weak signal this is all about.
- **Call forwarding when unreachable** to an internet phone number, answered on the phone over Wi-Fi. Incoming calls only.
- **Android's phone software in a container next to Droidian.** We found no working example, and it needs most of Android.

## Traps, for whoever goes on

- **Do not send the modem requests nobody has sent it before without a plan for a hard restart.** One read-only watcher of
  ours froze the whole phone. We never found out which request did it. Since then we check a message's layout in the
  phone's own Qualcomm library before sending it.
- **Start `netmgrd` at normal kernel speed, with the netd stand-in already running, and check it before every run.** With
  the screen off the power saver sets `/sys/module/rcutree/parameters/jiffies_till_first_fqs` and `..._next_fqs` to 300 and
  `/sys/kernel/rcu_normal` to 1. A `netmgrd` started then is half set up and crashes at the first tunnel link. Write 2, 2
  and 0 first, then end `netmgrd` so a new one starts. Mobile data is gone for a few minutes after that and comes back.
- **Check that the handover really happened before reading anything else from a run.** Two of our runs showed nothing
  because it had not, and we only saw that afterwards.
- **Do not use `qmicli` for the modem's profile store (`--pdc-...`) on this phone.** It crashes with a segmentation fault
  as soon as it opens the modem for such a command, and its list command would fire one request per stored profile, about
  140 in a row. Single requests sent directly work: which profile is active, what a stored one is called, loading a file.
- **With LTE gone and Wi-Fi announced, "mobile data" runs through the carrier's gateway.** It looks like success. It is not
  calls.
- **Calls not coming back after a test?** See step 33. In short: wait for mobile data, restart the two calling helpers,
  radio off, `addr_gen_mode` 0 and `accept_ra` 2 on every `rmnet_data` link, radio on. No phone restart needed.
- **The netd stand-in does not block registration.** We believed that for a day. It was the leftovers of step 33.
- **A Wi-Fi network without IPv6 needs a route for the modem's IPv6 packets,** for packets coming in from the modem's tunnel
  links only. Without it the tunnel for calls comes up and nothing goes through.
- **Taking LTE away for a test used to cost a restart.** That turned out to belong to the broken `netmgrd` above. With a
  healthy one, calls came back by themselves when LTE was allowed again.
- **Put LTE back in the allowed modes with LTE named first.** `qmicli` takes the search order from the order you give.
- **Switching eSIM plans for a test takes minutes,** and the command must be left to finish.
