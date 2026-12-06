#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/arctic

# API levels. Stock: ro.product.first_api_level=36, ro.board.first_api_level=33.
# The twrp-14.1 (Android 14) build only knows levels <= 34, so use the vendor level.
PRODUCT_SHIPPING_API_LEVEL := 33
BOARD_SHIPPING_API_LEVEL := 33

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    init_boot \
    odm \
    product \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_odm \
    vbmeta_product \
    vbmeta_system \
    vbmeta_system_ext \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# fastbootd
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd

# Boot control HAL (stock: vendor.sprd.hardware.boot@1.2-service).
# TWRP needs it for slot switching; added once we know which build works (stock blob vs AOSP).
# TODO(phase3): bootctrl in recovery

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)
