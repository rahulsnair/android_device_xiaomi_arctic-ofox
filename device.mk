#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/arctic

# API levels. Stock: ro.product.first_api_level=36, ro.board.first_api_level=33.
# The recovery runs on the stock (API 33) vendor, so it uses the vendor level.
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

# Boot control HAL: the stock vendor.sprd.hardware.boot@1.2-service runs from recovery/root
# (init.recovery.arctic.rc), so no AOSP bootctrl package here.

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)
