# OrangeFox device tree: Redmi A7 Pro (arctic)

Unisoc T7250 (ums9230), A/B + Virtual A/B. No recovery partition: the recovery lives in `vendor_boot`.
Stock firmware OS3.0.5.0.WBVINXM (Android 16, vendor API 33).

Branches: `fox_16.0` (OrangeFox R12.0), `twrp-14.1` (earlier TWRP build).
Installing: [INSTALL.md](INSTALL.md).

## Source

- OrangeFox `fox_16.0` manifest.
- `bootable/recovery`: fork `rahulsnair/android_bootable_recovery-ofox`, branch `fox_16.0-arctic`
  (upstream + [patches](patches/README.md)), via `.repo/local_manifests/arctic.xml`.
- This tree at `device/xiaomi/arctic`.

## Build

```bash
export FOX_BUILD_DEVICE=arctic
source build/envsetup.sh
lunch twrp_arctic-bp2a-eng
m vendorbootimage
```

After changing files outside this tree, delete `out/target/product/arctic/{recovery,vendor_ramdisk}` and
`obj/PACKAGING/{recovery,vendor_ramdisk_fragments}_intermediates`: the relink step keeps stale libraries.

The built `vendor_boot.img` is not flashed as-is. `obj/PACKAGING/vendor_ramdisk_fragments_intermediates/recovery.cpio.lz4`
is repacked onto the stock `vendor_boot`, which keeps the stock kernel modules, fstab and DTB.
`installer/patch-vendor-boot.py` does this for any firmware's `vendor_boot.img` (copy `recovery.cpio.lz4` next to it).

## Notes

- `vendorsetup.sh`: OrangeFox variables. `OF_SCREEN_H`/`OF_STATUS_H` are theme units (1080-wide grid).
- `init.recovery.arctic.rc`: stock Trusty TEE stack for decryption, health and boot control HALs, flashlight shim.
  `ro.build.version.release` is reset to 16 for keymint (OrangeFox's foxstart.sh sets the vendor release).
- `prodnv` is never mounted.
- Stock files and where they come from: `proprietary-files.txt`.
