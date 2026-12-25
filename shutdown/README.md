# A restart that does not get stuck

With the screen off, our phone sometimes seemed to hang when it was told to restart or switch off. Once it looked dead,
and we had to hold the power button.

## Why

Droidian's power saver, `mobile-power-saver`, saves energy while the screen is off. Among other things it makes a part of the kernel
called RCU take its time: it sets `rcu_normal` to 1 and the two `jiffies_till_*_fqs` values to 300. Waiting for RCU then takes 1 to 5 seconds
instead of milliseconds. Nobody notices that on a sleeping phone.

If the power saver is stopped with the screen off, it leaves these settings as they are. A shutdown has to wait for RCU very many times: for
each network device it takes down, each file system it lets go. All those waits add up, and it looks as if the phone hangs.

We first suspected the modem's network driver, because the log stopped there. It was only one of those who had to wait.

## What this does

Two small systemd units set the normal speed again, by running `sfduo-fast-shutdown`: one when the shutdown starts, one after the
user's session, and with it the power saver, has ended. While the phone is running they do nothing, so the power saver keeps its effect.

## Install

Nothing has to be built. Copy this folder to the phone, and there:

```
sudo bash shutdown/install-shutdown.sh
sudo bash shutdown/install-shutdown.sh check
sudo bash shutdown/install-shutdown.sh --restore    # removes it
```

It works from the next restart on. After that restart, `check` shows the values it found and the ones it set, in the order first, next,
`rcu_normal`, `rcu_expedited`. `RCU was 300 300 1 0` means that the slow setting was active and the phone would have been slow to shut down.

## What has been tested

- On our phone since 25 December 2026: six restarts, on the old kernel (4.14.190) and the new one (4.14.357), 13 to 18 seconds each
  from the request to the end of the log. In one of them the slow setting was found active at the start.
- The power saver often wakes up by itself when a shutdown starts, and then there is nothing to fix. So this is good evidence, not proof,
  that the phone can no longer get stuck.
- The values it sets are the defaults of the Duo's kernel. Do not copy them to another phone without looking.
- This installer is new. Installing, stopping and removing were tried on a PC; on our phone the same three files were put in place by an earlier script.

The better place for the fix is the power saver itself: it should put the values back when it is stopped. We have not offered that to Droidian yet.
