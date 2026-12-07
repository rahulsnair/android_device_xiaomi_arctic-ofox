# OrangeFox R12.0 for Redmi A7 Pro (arctic): install guide

Unofficial build `v0.2-ofox`. Flash at your own risk.

## Requirements

| | Check |
|---|---|
| Redmi A7 Pro (`arctic`) | `adb shell getprop ro.product.device` → `arctic` |
| Firmware **OS3.0.5.0.WBVINXM** | `adb shell getprop ro.build.version.incremental` → `OS3.0.5.0.WBVINXM` |
| Unlocked bootloader | orange warning at boot |

**Other firmware: do not flash.** OrangeFox lives in `vendor_boot`, which also holds the kernel modules that
Android and the recovery load at boot. They must match the kernel of your firmware build, not just the Android version.
Another region or build is only safe if the `images/vendor_boot.img` of its fastboot ROM has sha256
`689d627da2560758e4990fcae7f6c9add3de0466a9d21a78c1eeb1028ff07c1f`.

You need:
- [Android platform-tools](https://developer.android.com/tools/releases/platform-tools)
- `OrangeFox-R12.0-arctic-vendor_boot-20261207-vb14.img`,
  sha256 `6c823663983b2a70b57094f328d8d21c35f090d0689c501a72fdb774b9435f2c`
- `images/vendor_boot.img` from the official OS3.0.5.0.WBVINXM fastboot ROM, to go back to stock

## Install

Flash from **fastbootd**, not from the bootloader. In the bootloader (Vol− + Power), `fastboot flash` hangs at
`Fetching super (offset=0, size=100000)`. Nothing is written then: press Ctrl+C.

1. With USB debugging on:

       adb reboot fastboot

2. On the fastbootd screen:

       fastboot getvar is-userspace      # must be: yes
       fastboot getvar current-slot      # a or b

3. Flash to the current slot (here `b`):

       fastboot flash vendor_boot_b OrangeFox-R12.0-arctic-vendor_boot-20261207-vb14.img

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
