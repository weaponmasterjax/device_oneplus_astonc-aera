#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/oneplus/astonc

# Shipping API level (SM8550 / OnePlus Ace 3 shipped with Android 13 / API 33)
BOARD_SHIPPING_API_LEVEL    := 33
PRODUCT_SHIPPING_API_LEVEL  := 33

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Kernel / OTA
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
PRODUCT_ENABLE_UFFD_GC                        := true

PRODUCT_PACKAGES += \
    lpflash \
    lpmake \
    lpunpack \
    aera-gpu-probe \
    android.hardware.boot-service.qti.recovery \
    android.hardware.health-service.astonc_recovery \
    vendor.qti.hardware.vibrator.service.oplus

# Adreno 740 hardware EGL/GLES2 acceleration (software renderer remains automatic fail-safe)
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=adreno

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# AERA recovery settings
$(call inherit-product, $(LOCAL_PATH)/aera_astonc.mk)
