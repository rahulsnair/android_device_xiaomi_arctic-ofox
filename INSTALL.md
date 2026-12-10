# OrangeFox R12.0 for Xiaomi REDMI A7 Pro / POCO C81 Pro / POCO C81 (arctic): install guide

Unofficial build `v0.2-ofox`. Flash at your own risk.

## Requirements

- REDMI A7 Pro, POCO C81 Pro or POCO C81 (`adb shell getprop ro.product.device` → `arctic`), unlocked bootloader
- [Android platform-tools](https://developer.android.com/tools/releases/platform-tools)
- `images/vendor_boot.img` from the official fastboot ROM of **the firmware on your phone**
  (`adb shell getprop ro.build.version.incremental`). It is also your way back to stock.

## Get the image for your firmware

OrangeFox lives in `vendor_boot`, which also holds the kernel modules Android boots with. They must come from
your firmware, so the image is made from your firmware's `vendor_boot.img`:

- **OS3.0.5.0.WBVINXM:** use the prebuilt `OrangeFox-R12.0-arctic-vendor_boot-20261207-vb14-OS3.0.5.0.WBVINXM.img`,
  sha256 `853f3cf327f105fdb9a0f633aad4e50598c0dd41d159e6e4ff152eb6754b0648`.
- **Any other firmware:** make it with the patcher (Python 3 and `lz4` needed):

      python3 installer/patch-vendor-boot.py vendor_boot.img -o OrangeFox-vendor_boot.img

  It keeps your firmware's modules, fstab and DTB and replaces only the stock recovery. Only OS3.0.5.0.WBVINXM
  has been tested: on other firmware, decryption may not work.

## Install

Flash from **fastbootd**, not from the bootloader. In the bootloader (Vol− + Power), `fastboot flash` hangs at
`Fetching super (offset=0, size=100000)`. Nothing is written then: press Ctrl+C.

1. With USB debugging on:

       adb reboot fastboot

2. On the fastbootd screen:

       fastboot getvar is-userspace      # must be: yes
       fastboot getvar current-slot      # a or b

3. Flash to the current slot (here `b`):

       fastboot flash vendor_boot_b OrangeFox-vendor_boot.img      # your image

4. Reboot to Android. Choose **Reboot → Reboot to system** on the phone, or run `fastboot reboot`.
   Don't use `fastboot reboot recovery` here: it only returns to the old recovery, which is still running.
5. Open OrangeFox:

       adb reboot recovery

   Or power off and hold **Vol+ + Power**.

## First boot

- The orange "unlocked" screen stays ~10 s. Press Power to skip it.
- Touch starts ~20 s after OrangeFox appears.
- If Android has a PIN or password, OrangeFox asks for it to decrypt /data.

## Status

**Works:** decryption, backup, adb, MTP, sideload, fastbootd, microSD, USB-OTG (first partition only),
flashlight, battery.

**Untested:** restore, flashing ROM zips.

## Notes

- An OTA update replaces OrangeFox with stock. Don't flash this build again on newer firmware.
- Never relock the bootloader with a modified image.
- Don't touch NV, modem, `prodnv` or `persist`: they are unique to your phone.

## Back to stock

From fastbootd:

    fastboot flash vendor_boot_b vendor_boot.img      # current slot
    fastboot reboot

If the phone no longer boots, fastbootd is gone too (it lives in `vendor_boot`). Flash `vendor_boot.img` from the
bootloader (Vol− + Power) with **platform-tools r35.0.2**: version 37 hangs there at `Fetching super`.
Download: `https://dl.google.com/android/repository/platform-tools_r35.0.2-<linux|windows|darwin>.zip`

    fastboot flash vendor_boot_b vendor_boot.img
    fastboot reboot

## Credits

[OrangeFox](https://orangefox.download) (unofficial build, not supported by them), TeamWin, AOSP,
Zhafron Adani Kautsar (sprd_drm display patches).

To report a problem, send `/tmp/recovery.log` (`adb pull /tmp/recovery.log`).
