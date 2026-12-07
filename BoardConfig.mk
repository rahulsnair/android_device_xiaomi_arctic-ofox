#
# SPDX-License-Identifier: Apache-2.0
#
# Redmi A7 Pro / POCO C81 (Pro): codename arctic, Unisoc T7250 (ums9230 / qogirl6).
# Values marked "stock:" were verified from the stock firmware (see Workdir docs/DEVICE.md).

DEVICE_PATH := device/xiaomi/arctic

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
# TWRP 14.1 crypto links the *-ndk_platform AIDL libs (bootable/recovery/Android.mk, libtar)
NEED_AIDL_NDK_PLATFORM_BACKEND := true

# Architecture (stock: 2x Cortex-A75 + 6x Cortex-A55; vendor ships 32-bit libs too)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a75

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

# Platform
TARGET_BOARD_PLATFORM := ums9230
TARGET_BOOTLOADER_BOARD_NAME := arctic
TARGET_NO_BOOTLOADER := true
TARGET_USES_UEFI := false

# A/B
AB_OTA_UPDATER := true
BOARD_USES_RECOVERY_AS_BOOT := false
TARGET_NO_RECOVERY := false

# Kernel: GKI boot.img is never built here; we only build vendor_boot.
# The kernel modules TWRP needs come from the stock vendor_boot ramdisk
# (modules.load.recovery) when we repack, see Workdir tools/.
TARGET_NO_KERNEL := true

# Boot image layout (stock vendor_boot header v4, see docs/stock-index/bootimg/vendor_boot.txt)
BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x05400000
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_DTB_OFFSET := 0x01f00000
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_KERNEL_PAGESIZE)
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)

# stock vendor cmdline is exactly "console=ttyS1,115200n8 bootconfig bootconfig":
# the build appends one "bootconfig" itself because BOARD_BOOTCONFIG is set.
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8 bootconfig
BOARD_BOOTCONFIG := androidboot.hardware=arctic

# DTB: stock vendor_boot carries an AOSP DT table (magic d7b7ab1e) with one entry,
# 144555 bytes. Kept byte-identical (single file, the build just cats it).
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb

# Recovery lives in vendor_boot (no recovery partition)
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_RAMDISK_USE_LZ4 := true

# Partitions (stock sizes, bytes)
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 104857600
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 104857600
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
BOARD_DTBOIMG_PARTITION_SIZE := 8388608

# Dynamic partitions (stock super 10200547328, group group_unisoc max 10190061568)
BOARD_SUPER_PARTITION_SIZE := 10200547328
BOARD_SUPER_PARTITION_GROUPS := group_unisoc
BOARD_GROUP_UNISOC_SIZE := 10190061568
BOARD_GROUP_UNISOC_PARTITION_LIST := \
    odm \
    product \
    system \
    system_dlkm \
    system_ext \
    vendor \
    vendor_dlkm

# Filesystems (stock: all logical partitions erofs, data f2fs)
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_USES_METADATA_PARTITION := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888

# AVB: not needed for vendor_boot on an unlocked bootloader
# (stock init_boot was modified and booted fine, DEVICE.md); verify the same for vendor_boot on first flash.
BOARD_AVB_ENABLE := true
# We never build or flash vbmeta from this tree.

# Security patch / version (stock, for keymint/decryption later)
# PLATFORM_VERSION is left at the tree default: overriding it to 16 breaks the CTS version check
# in twrp-14.1. Revisit if keymint needs a matching os_version for decryption.
# Must equal stock (ro.build.version.security_patch): a newer patch level in recovery can make Trusty keymint
# "upgrade" key blobs that stock Android then cannot use (bootloop) once decryption is on.
PLATFORM_SECURITY_PATCH := 2026-09-01
VENDOR_SECURITY_PATCH := 2026-03-05
BOOT_SECURITY_PATCH := 2026-09-01

# SELinux: recovery domain permissive (sepolicy/recovery/recovery.te); goes into recovery_sepolicy via .vendor
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/recovery

# --- TWRP ---
TW_THEME := portrait_hdpi
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1600
TARGET_SCREEN_DENSITY := 320
RECOVERY_SDCARD_ON_DATA := true
TW_EXTRA_LANGUAGES := true
TW_USE_TOOLBOX := true
TW_INCLUDE_FASTBOOTD := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_NTFS_3G := true
TW_EXCLUDE_APEX := true
TW_HAS_EDL_MODE := false
TW_DEVICE_VERSION := arctic
# Backup folder named after ro.serialno instead of the literal "serialno"
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true

# Status bar: 74 px notch centered (stock cutout x 319..401)
TW_STATUS_ICONS_ALIGN := center
TW_CUSTOM_CPU_POS := 50
TW_CUSTOM_CLOCK_POS := 450
TW_CUSTOM_BATTERY_POS := 790

# Display / brightness (stock sysfs path; max verified on device)
TW_BRIGHTNESS_PATH := "/sys/class/backlight/sprd_backlight/brightness"
# sysfs max_brightness on device = 4095
TW_MAX_BRIGHTNESS := 4095
TW_DEFAULT_BRIGHTNESS := 1600
TW_NO_SCREEN_BLANK := true

# Battery: read /sys/class/power_supply/battery directly. Through the recovery health HAL
# ("healthd: battery none chg=") the status bar intermittently showed 0% / not charging (orange "!").
TW_USE_LEGACY_BATTERY_SERVICES := true

# USB: own configfs gadget rc (recovery/root/init.recovery.usb.rc), TWRP default is android_usb only
TW_EXCLUDE_DEFAULT_USB_INIT := true

# Kernel modules
# vendor_boot ramdisk: init loads modules.load.recovery (stock list, 166 .ko: drm, trusty, ufs, usb, ...).
# Touch (Novatek NT36528A, or Chipone ICNL9916X on the other panel) is only in vendor_dlkm,
# so TWRP loads it after mounting vendor_dlkm (deps resolved from vendor_dlkm modules.dep).
# touch (lct_tp/xiaomi_touch/novatek/chipone) + rear flash chip AW3641 (GPIO, "sprd,flash-aw3641"; only in vendor_dlkm)
TW_LOAD_VENDOR_MODULES := "lct_tp.ko xiaomi_touch.ko novatek_nt36528a_spi_ts.ko chipone_icnl9916x_spi_ts.ko flash_ic_aw3641.ko"
TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI := true

# Crypto (stock: FBE v2 aes-256-xts + metadata encryption, keymint 2.0 + gatekeeper on Trusty)
# TODO(phase3): the vendor keymint/gatekeeper services must run in recovery before decryption works.
# DISABLED for now (user decision 2026-12-06): twrp-14.1 libtar needs fscrypt_policy/get_policy_descriptor,
# which only TeamWin vold android-12.1 has (the vold "[2/2]" change is missing in 14.x). Re-enable after
# porting that change (needs user approval: synced-source edit).
#TW_INCLUDE_CRYPTO := true
#TW_INCLUDE_CRYPTO_FBE := true
#TW_INCLUDE_FBE_METADATA_DECRYPT := true
#TW_USE_FSCRYPT_POLICY := 2
# twrp_ramdisk (bootable/recovery/prebuilt/Android.mk) always copies system/etc/task_profiles.json,
# but only requires the module when crypto is on. Build it explicitly.
TARGET_RECOVERY_DEVICE_MODULES += task_profiles.json

# Debug
TARGET_USES_LOGD := true
TWRP_INCLUDE_LOGCAT := true
TARGET_RECOVERY_DEVICE_MODULES += debuggerd
TW_RECOVERY_ADDITIONAL_RELINK_BINARY_FILES += $(TARGET_OUT_EXECUTABLES)/debuggerd
