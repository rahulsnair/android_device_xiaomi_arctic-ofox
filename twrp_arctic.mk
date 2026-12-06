#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/arctic

# Platform
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# Virtual A/B (stock: VAB + compression, userspace snapshots, xor).
# launch_with_vendor_ramdisk puts snapuserd in the vendor ramdisk, as stock does.
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# TWRP common
$(call inherit-product, vendor/twrp/config/common.mk)

# Device
$(call inherit-product, $(DEVICE_PATH)/device.mk)

PRODUCT_DEVICE := arctic
PRODUCT_NAME := twrp_arctic
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi A7 Pro
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_RELEASE_NAME := Redmi A7 Pro
