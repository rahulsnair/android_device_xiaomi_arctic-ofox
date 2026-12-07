# OrangeFox R12.0 for Redmi A7 Pro (`arctic`): installation guide

Unofficial build, `v0.2-ofox` (build vb14, 2026-12-07).

> **Read all of this before flashing.** You flash at your own risk. The image only works on the exact firmware
> listed below, and the bootloader must already be unlocked.

## 1. Does it fit your phone?

| Requirement | How to check |
|---|---|
| Redmi A7 Pro, codename **arctic** (Unisoc T7250) | Settings → About phone, or `adb shell getprop ro.product.device` → `arctic` |
| Firmware **OS3.0.5.0.WBVINXM** (HyperOS 3, Android 16, India) | `adb shell getprop ro.build.version.incremental` → `OS3.0.5.0.WBVINXM` |
| **Unlocked bootloader** | Orange "unlocked" warning at boot, or `fastboot getvar unlocked` → `yes` |

**Different firmware version or region? Do not flash.** There is no recovery partition on this phone:
OrangeFox lives inside `vendor_boot`, which also holds the kernel modules, fstab and device tree that **Android itself**
boots with. This image carries the `vendor_boot` of OS3.0.5.0.WBVINXM; on any other firmware Android may not boot.
POCO C81 / other variants are untested.

## 2. What works

Tested on one phone: display, touch, adb, MTP, adb sideload, **decryption of /data** (no lock screen and PIN),
backup, slot-aware fastbootd, microSD, USB-OTG (FAT32/exFAT/NTFS sticks), flashlight, vibration, battery.

Not tested: **restore** and **flashing ROM zips**. Don't rely on them yet.

## 3. What you need

- PC with `adb` and `fastboot` ([Android platform-tools](https://developer.android.com/tools/releases/platform-tools)).
  Windows: install the Google USB driver if `fastboot devices` shows nothing.
- `OrangeFox-R12.0-arctic-vendor_boot-20261207-vb14.img`
  sha256 `6c823663983b2a70b57094f328d8d21c35f090d0689c501a72fdb774b9435f2c`
  (check: Linux `sha256sum <file>`, Windows `certutil -hashfile <file> SHA256`).
- **Your way back:** the official **fastboot ROM** for OS3.0.5.0.WBVINXM. Extract it and keep its
  `images/vendor_boot.img`: flashing that restores stock (Section 7). Get it **before** you start.
- Phone charged above 50 %.

## 4. Important: flash from fastbootd, not from the bootloader

The Unisoc bootloader's fastboot (the black screen you get with Vol− + Power) does not answer two commands
that recent platform-tools send before flashing. `fastboot flash` then **hangs forever** at:

    Fetching super (offset=0, size=100000)

Nothing is written when this happens: press Ctrl+C and unplug. To avoid it, flash from **fastbootd**
(userspace fastboot, part of the recovery). It works with any platform-tools version.

## 5. Install

1. Enable USB debugging in Android, connect, accept the prompt. `adb devices` should show the phone.
2. Reboot into fastbootd:

       adb reboot fastboot

   The phone shows the stock recovery's fastbootd screen. Check:

       fastboot devices                  # serial + "fastboot"
       fastboot getvar is-userspace      # must say: yes
       fastboot getvar current-slot      # a or b, note it

3. Flash to the **current slot** only (replace `b` with your slot):

       fastboot flash vendor_boot_b OrangeFox-R12.0-arctic-vendor_boot-20261207-vb14.img

   It should say `OKAY` in a few seconds.
4. Boot it:

       fastboot reboot recovery

## 6. First boot

- The orange "unlocked / can't verify" screen stays ~10 s (or press Power). That is normal for any modified image.
- **Touch starts ~20 s after the OrangeFox screen appears** (the touch driver loads late). Wait before tapping.
- With a PIN/pattern/password set in Android, OrangeFox asks for it to decrypt /data. Without one, it decrypts on its own.
- Back to Android: Reboot → System. Android boots normally; your data and keys are not changed.

Later, to get into OrangeFox: `adb reboot recovery`, the Reboot menu of any recovery, or power off and hold
**Vol+ + Power**.

## 7. Go back to stock

From fastbootd (or OrangeFox → Reboot → Fastboot), with the `vendor_boot.img` from the official fastboot ROM:

    fastboot flash vendor_boot_b vendor_boot.img      # your current slot
    fastboot reboot

## 8. Things to know

- **OTA updates:** an OTA installs stock `vendor_boot` on the other slot, so OrangeFox is gone after an update.
  This build is also tied to OS3.0.5.0.WBVINXM: wait for a build for the new firmware before flashing again.
- **Never** run the fastboot ROM's `flash_all_lock` script (relocks the bootloader) and don't relock with a modified image.
- Don't flash NV, modem, `prodnv`, `persist`, or other calibration partitions from OrangeFox: losing them breaks
  IMEI/radio and they are unique to your phone. This build hides them on purpose.
- USB-OTG: only the **first partition** of a stick is mounted; bootable ISO sticks (Ventoy, installers) won't mount.
  Unmount before unplugging.
- The default time zone is IST (India); change it in OrangeFox settings if needed.

## 9. Credits

- [OrangeFox Recovery](https://orangefox.download) team (this build is unofficial and not supported by them)
- TeamWin (TWRP), AOSP
- Zhafron Adani Kautsar (Meizu mBlu 21 recovery tree): the sprd_drm display patches
- Xiaomi / Unisoc: stock firmware components used for decryption, boot control and touch

## Reporting problems

Say which step failed and attach `/tmp/recovery.log`: OrangeFox → Menu → Copy log, or
`adb pull /tmp/recovery.log` while OrangeFox is running.
