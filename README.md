# TWRP device tree: Redmi A7 Pro / POCO C81 (Pro), `arctic`

Unisoc T7250 (ums9230), A/B + Virtual A/B, boot header v4 with `init_boot`; **recovery lives in `vendor_boot`**
(no recovery partition). Built against minimal-manifest-twrp `twrp-14.1`. Bring-up status: **untested, do not flash**.

## Build
```bash
cd ~/android/twrp
source build/envsetup.sh
lunch twrp_arctic-ap2a-eng
m vendorbootimage
```

## Important
`vendor_boot` also carries the normal-boot vendor ramdisk (first-stage kernel modules + `fstab.arctic`) and the DTB.
The image built here is NOT flashed as-is: it is repacked onto the stock `vendor_boot`
(stock modules, fstab and DTB + this TWRP ramdisk) and diffed against stock before any flash.
See the bring-up repo (`tools/`, `docs/SAFETY.md`).

## Prebuilts
- `prebuilt/dtb/arctic-dt-table.dtb`: the DTB section of stock `vendor_boot`
  (HyperOS OS3.0.5.0.WBVINXM), an AOSP DT table with one entry, byte-identical.
- `recovery/root/ueventd.arctic.rc`: from the stock `vendor_boot` ramdisk.
