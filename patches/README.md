# Source patches outside the device tree (applied with the user's approval)

Apply after every `repo sync` of ~/android/ofox:

    cd ~/android/ofox/bootable/recovery
    git checkout -b arctic-sprd-drm
    git am ../../device/xiaomi/arctic/patches/fox_16.0/bootable/recovery/*.patch

| Patch | Why |
|---|---|
| bootable/recovery 0001 minuitwrp: use the legacy KMS drm backend | OrangeFox 16 minuitwrp is atomic-only (Qualcomm SDE); Unisoc sprd_drm rejects the atomic commit (ret=-22) -> no UI. Approved 2026-12-07. |
| bootable/recovery 0002 minuitwrp: keep a draw surface when a page flip is refused | sprd_drm answers drmModePageFlip with EBUSY; fall back to drmModeSetCrtc instead of returning NULL (SIGSEGV). Approved 2026-12-07. |

Source: Meizu mblu21 recovery tree (author Zhafron), patches/fox_16.0/bootable/recovery.
