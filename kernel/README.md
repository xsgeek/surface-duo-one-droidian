# The kernel

Our Duo runs **Linux 4.14.357, built with clang 18**. It is Microsoft's published kernel for the Surface Duo (4.14.190, from 2020)
merged with the 4.14 kernel that [LineageOS](https://github.com/LineageOS/android_kernel_qcom_sm8150) still maintains for this
chip. One script builds it, on Arm64 and on ordinary Intel/AMD PCs.

> [!WARNING]
> It runs on one phone, since 25 December 2026. A kernel that does not fit means a phone that does not start. Start it from the
> computer first, without writing it to the phone, and read the port's
> [safety guide](https://github.com/alghiffaryfa19/surfaceduo-droidian/blob/main/docs/SAFETY.md).

## Build

On Ubuntu 24.04, also in WSL. About 6 GB of disk; no phone and no root needed after the first line:

```
sudo apt install clang-18 lld-18 llvm-18 build-essential binutils-aarch64-linux-gnu bc bison flex libssl-dev libelf-dev python3 git curl kmod rsync cpio
bash kernel/build-kernel.sh
```

It gets the sources, builds, checks that every function the modules import carries the checksum they were built with, and ends with
`KERNEL_BUILD_OK`. In WSL, keep the folder inside Linux, not under `/mnt/c`.

| In `kernel/work/out/` | |
|---|---|
| `Image.gz` | the kernel |
| `modules-<release>.tar.gz` | the Wi-Fi driver and 23 sound modules |
| `config`, `symbols` | the settings and the checksums, to compare two builds |

| Tried on 25 December 2026 | Jobs | Time, without the download |
|---|---|---|
| Arm64: Windows on Arm, WSL | 16 | 3 min 54 s |
| Intel Core i7-11370H (4 cores), WSL | 6 | 9 min 29 s |

Both give the same 1,919 settings and the same 12,579 checksums as the kernel on our phone. At the end the script prints a short sum of each:
`50559afa35ec9e74` for the settings, `0a93c1aa7efa6ebb` for the checksums. If yours are the same, the modules of one build fit the kernel of the other.
The files themselves are not the same byte for byte. The kernel on our phone was built on Arm; the one from Intel has not been started on a phone.

`WORK=`, `JOBS=` and `SUFFIX=` change the folder, the number of jobs and the end of the release name.

## Try it on a phone

You need a Duo on which Droidian from the port already runs, and the boot image it starts with.

1. **Modules first.** Unpack `modules-<release>.tar.gz` into `/usr/lib/sfduo/modules/` on the phone. Each kernel has its own folder there,
   so the present one stays as it is. Without them there is no sound and no Wi-Fi.
2. **Put the kernel into your own boot image:** `python3 kernel/put-in-boot-image.py boot.img kernel/work/out/Image.gz boot-new.img`.
   Only the kernel changes; the ramdisk and your phone's device tree stay.
3. **Start it from the computer,** from the boot menu: `fastboot boot boot-new.img`. Nothing is written. The next restart brings the old kernel back.
4. Check battery level, sound, a call, Wi-Fi, both screens and sleep.
5. Write it to **one** slot only, and keep the old image in the other.

## What is in it

`duo-on-lineage.bundle` is a git bundle with our commits. The script puts it on top of two commits from LineageOS's repository. Afterwards
`kernel/work/linux` is a git repository where you can go on working: `git log`, change, run the script again. It
builds what is checked out there, your changes included.

- **Microsoft's sources** (release 2022.902.48) on the Qualcomm commit they match best, so that git has a real common ancestor
- **The port's** patches and settings, and Droidian's
- **The merge** with 4.14.357. The sound drivers are Microsoft's, whole; LineageOS's later sound fixes are not in
- **For clang 18:** missing prototypes, a wrong size in a sound driver, warnings that no longer stop the build
- **Two fixes:** the sound card was missing when the sound modules load late, and a warning in the network code

`wlan-4.14.357.patch` is three small changes for Microsoft's Wi-Fi driver.

## Compared with the kernel before

- Newer: 167 later 4.14 releases' worth of fixes, among them protection against Spectre-BHB. Stack variables start as zero.
- Gone: infrared support (the Duo has none) and speculative page faults (LineageOS removed them).
- The closed drivers and firmware of the phone are the same as before, and as old.

## What we know does not work

- Microsoft's unmerged 4.14.190 sources also build with clang 18, but that kernel **does not start** on our phone. We do not know why.
- The start-up log has two messages the old kernel did not have, about a graphics counter and a call to the secure firmware. We have not
  noticed an effect.
