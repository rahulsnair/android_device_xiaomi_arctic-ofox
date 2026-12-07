# Patches outside the device tree

`bootable/recovery` comes from our fork via `.repo/local_manifests/arctic.xml`
(`rahulsnair/android_bootable_recovery-ofox`, branch `fox_16.0-arctic`), which already contains these
patches on top of OrangeFox `fox_16.0`. The copies here document them and allow re-applying after rebasing
the fork on a newer upstream:

    cd ~/android/ofox/bootable/recovery
    git rebase OrangeFox/fox_16.0      # or: git am ../../device/xiaomi/arctic/patches/fox_16.0/bootable/recovery/*.patch

| Patch | Why |
|---|---|
| 0001 minuitwrp: use the legacy KMS drm backend | OrangeFox 16 minuitwrp is atomic-only (Qualcomm SDE); Unisoc sprd_drm rejects the atomic commit (ret=-22) -> no UI. |
| 0002 minuitwrp: keep a draw surface when a page flip is refused | sprd_drm answers drmModePageFlip with EBUSY; fall back to drmModeSetCrtc instead of returning NULL (SIGSEGV). |

Source: Meizu mblu21 recovery tree (author Zhafron Adani Kautsar), Apache-2.0.
