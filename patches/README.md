# Patches outside the device tree

Already in the `bootable/recovery` fork (branch `fox_16.0-arctic`). Kept here to re-apply on a newer upstream:

    cd bootable/recovery
    git am ../../device/xiaomi/arctic/patches/fox_16.0/bootable/recovery/*.patch

| Patch | Why |
|---|---|
| 0001 minuitwrp: use the legacy KMS drm backend | Unisoc sprd_drm rejects atomic commits (no UI). |
| 0002 minuitwrp: keep a draw surface when a page flip is refused | sprd_drm returns EBUSY on page flip; fall back to drmModeSetCrtc (else SIGSEGV). |

From the Meizu mBlu 21 recovery tree (Zhafron Adani Kautsar), Apache-2.0.
