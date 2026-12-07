# OrangeFox device tree: Redmi A7 Pro / POCO C81 (Pro), `arctic`

Unisoc T7250 (ums9230), A/B + Virtual A/B, boot header v4 with `init_boot`, **recovery lives in `vendor_boot`**
(no recovery partition). HyperOS 3 / Android 16 (stock OS3.0.5.0.WBVINXM), vendor API 33.

Branches: `fox_16.0` = OrangeFox R12.0 (this), `twrp-14.1` = the earlier TWRP 14.1 build (fallback).

## Status (`v0.2-ofox`, build vb14, 2026-12-07)

Tested on one device:

| Works | Notes |
|---|---|
| Display, touch, adb, MTP, adb sideload | display needs the 2 minuitwrp patches (sprd_drm rejects atomic KMS); touch responds ~20 s after boot (driver delay) |
| /data decryption, FBE v2 + metadata | no lock screen and PIN tested; stock Trusty keymint 2.0, gatekeeper, Weaver, storage proxies |
| Backup (byte-exact vs partitions), Reboot -> System | Android's key blobs are not modified (OrangeFox's vold keeps "upgraded" blobs in /tmp) |
| fastbootd | slot-aware (stock Unisoc boot control HAL): slot-count 2, current-slot, logical `_b` sizes |
| Flashlight, vibration, battery, brightness | flashlight via `sprd_flash` shim (AW3641) |
| MicroSD | mounted as `/sdcard1` |
| USB-OTG | host mode + USB mass storage (kernel verified); mounted as `/usb_otg` "USB-Storage" |

Not tested: restore, flashing ROM zips (skipped).

## Source
- OrangeFox fox_16.0 manifest (`gitlab.com/OrangeFox/Manifest`), synced to `~/android/ofox`.
- `bootable/recovery` from `rahulsnair/android_bootable_recovery-ofox`, branch `fox_16.0-arctic`
  (upstream + `patches/fox_16.0/bootable/recovery/*.patch`), via `.repo/local_manifests/arctic.xml`.
- This tree, cloned by hand: `git clone -b fox_16.0 git@github.com:rahulsnair/android_device_xiaomi_arctic-ofox.git device/xiaomi/arctic`

## Build
```bash
cd ~/android/ofox
export FOX_BUILD_DEVICE=arctic
source build/envsetup.sh
lunch twrp_arctic-bp2a-eng
m vendorbootimage
```
After changing anything outside this tree, delete the recovery staging dirs first
(`out/target/product/arctic/{recovery,vendor_ramdisk,ramdisk-recovery.img}`,
`obj/PACKAGING/{recovery,vendor_ramdisk_fragments}_intermediates`): OrangeFox's relink keeps stale libs.

## Flashing: never flash the built vendor_boot as-is
`vendor_boot` also carries the normal-boot vendor ramdisk (first-stage modules, `fstab.arctic`) and the DTB.
The recovery ramdisk (`obj/PACKAGING/vendor_ramdisk_fragments_intermediates/recovery.cpio.lz4`) is repacked onto
the stock `vendor_boot` of the installed firmware and diffed against it before flashing
(bring-up repo: `tools/repack-vendor-boot.sh`, `tools/compare-vendor-boot.sh`, `tools/safe-flash.sh`).
Flash only the current slot, from the bootloader, with an Android 14+ fastboot.

## Notes for maintainers
- `vendorsetup.sh`: OrangeFox vars. `OF_SCREEN_H`/`OF_STATUS_H` are in theme units (1080-wide grid: 720x1600 = 1080x2400).
  `OF_DEFAULT_TIMEZONE` is the owner's zone: change before publishing builds for others.
- `init.recovery.arctic.rc`: TEE stack start order, `ro.build.version.release` restore (OrangeFox's foxstart.sh sets it
  to the vendor release 13, keymint needs 16), Weaver, RPMB proxy, health + boot control HALs, flashlight shim.
- prodnv is never mounted and the prodnv storage proxy is not run (calibration partition).
- Prebuilts: `prebuilt/dtb/arctic-dt-table.dtb` = DTB section of stock `vendor_boot`, byte-identical.
- Proprietary files and their stock sources: `proprietary-files.txt` (licensing: bring-up repo `docs/LICENSING.md`).
