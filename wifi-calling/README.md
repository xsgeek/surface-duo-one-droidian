# Wi-Fi calling: what has been tried

**It does not work yet.** This page keeps track of every path we have tried to get calls over Wi-Fi on the first Surface Duo,
what worked on each, what didn't, and where each one ended. It is a record, not a how-to. Last updated 2027-01-01.

Why we want it: LTE is weak indoors where this phone lives. Texts get through, calls drop, and the Wi-Fi is good.

Left out on purpose: the carrier, the lines, addresses and logs. The test scripts are not in this repository yet, they still
carry details of our own phone.

> **Emergency calls have never been tested, on any path. Do not rely on this phone for them.**

## Where each path stands

| Path | State | Where it ended |
|---|---|---|
| 1. Android's own tunnel, on a newer Android system | Closed | The tunnel came up, but the only program that can make calls sits in the modem and cannot use a tunnel built by Android |
| 2. Through the modem, on Droidian (the way stock does it) | Open, stuck | The modem builds a working tunnel over Wi-Fi, but puts mobile data on it. It never moves calls to it |
| 3. Tunnel from Linux, around the modem | Open, stuck | The carrier's gateway answers us and asks the SIM its question. ofono cannot get the SIM's answer on this phone |
| Not tried | | Calling software on the Linux side, a small home cell, a signal booster |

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

The way stock does it: hand the modem what Android handed it, and let it do the rest. Open, but stuck.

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
| 8 | The same, watching every packet of the key exchange | The gateway accepts the SIM, the kernel gets the keys, and packets flow both ways through the tunnel |
| 9 | Opened ofono's data connection for calls (type `ims`), which stock always held, and answered `cnd`'s request for it as CneApp did | It opens over LTE, with the carrier's call servers. `cnd` takes our answer |
| 10 | Tried to keep LTE away for longer with a "3G only" setting | LTE was back in seconds. The setting does not do that here |

**What worked**
- Everything on our side of the tunnel: the lookup, the key exchange, the SIM check, the keys in the kernel, and traffic in
  both directions.
- We know what makes the modem try Wi-Fi at all: the radio is on and there is no LTE. The preference does not do it, and
  neither does a weak signal.

**What didn't**
- **The tunnel carried mobile data, not calls.** With LTE gone, ofono opened its internet connection as usual and the modem
  put that one through the gateway. The modem's own status shows the connection for calls staying where it was, in every run.
- The modem never asked how good the Wi-Fi is. On a phone where this works, that question comes before calls move.
- After a run with the radio switched off and on, calls sometimes stayed unregistered until the radio was switched off and
  on once more.

**Where it stands**
- Stuck at one point: nothing we send makes the modem move calls to Wi-Fi.
- Best guess, not proven: calls move only when three things are true at once. There is no LTE for a while, the data
  connection for calls is asked for during that time, and `cnd`'s request is answered. We had the last two only once, and
  LTE came back too fast that time.
- The carrier's settings inside the modem say cellular first and Wi-Fi second for calls, with an override that something
  else has to set. We have not found what set it on stock.
- Ways on from here: a way to keep LTE away for minutes, or the log of Qualcomm's calling helpers, which is switched off.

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
- After that comes the bigger half: registering for calls from Linux with the SIM's own calling identity, and carrying the
  sound. Others have done it on other phones. Nobody has on this one.

## Not tried

- **Calling software on the Linux side** (the second half of path 3).
- **A small home cell or a signal booster.** No Wi-Fi calling, but they would fix the weak signal this is all about.
- **Android's phone software in a container next to Droidian.** We found no working example, and it needs most of Android.

## Traps, for whoever goes on

- **Do not send the modem requests nobody has sent it before without a plan for a hard restart.** One read-only watcher of
  ours froze the whole phone. We never found out which request did it.
- **Start the netd stand-in before `netmgrd`.** The other way around, `netmgrd` crashes and mobile data is gone for minutes.
- **With LTE gone and Wi-Fi announced, "mobile data" runs through the carrier's gateway.** It looks like success. It is not
  calls.
- **Calls not coming back after a test?** Radio off, wait ten seconds, radio on, with nothing of ours running.
- **Switching eSIM plans for a test takes minutes,** and the command must be left to finish.
