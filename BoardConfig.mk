#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#
# OnePlus Ace 3 (astonc / PJE110 / OP5CF9L1) & OnePlus 12R (OP5D35L1)
# Platform: Qualcomm SM8550 (kalama)
# Every AERA_* macro below has been source-verified in AERA_DIR (see phase1_audit.md).
#

DEVICE_PATH := device/oneplus/astonc

# Building with minimal manifest
ALLOW_MISSING_DEPENDENCIES                      := true
BUILD_BROKEN_DUP_RULES                          := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES    := true
BUILD_BROKEN_NINJA_USES_ENV_VARS                += RTIC_MPGEN
BUILD_BROKEN_PLUGIN_VALIDATION                  := soong-libaosprecovery_defaults soong-libguitwrp_defaults soong-libminuitwrp_defaults soong-vold_defaults

# Architecture (aligned with sm8550-common)
TARGET_ARCH                 := arm64
TARGET_ARCH_VARIANT         := armv8-2a-dotprod
TARGET_CPU_ABI              := arm64-v8a
TARGET_CPU_VARIANT          := generic
TARGET_CPU_VARIANT_RUNTIME  := kryo300

# A/B Partitions (cross-ROM: AOSP standard + OPlus Stock my_*)
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS := \
    boot \
    dtbo \
    init_boot \
    odm \
    product \
    recovery \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm \
    my_bigball \
    my_carrier \
    my_company \
    my_engineering \
    my_heytap \
    my_manifest \
    my_preload \
    my_product \
    my_region \
    my_stock

# Bootloader & Platform
PRODUCT_PLATFORM                := kalama
TARGET_BOARD_PLATFORM           := kalama
TARGET_BOARD_PLATFORM_GPU       := qcom-adreno740
TARGET_BOOTLOADER_BOARD_NAME    := kalama
TARGET_NO_BOOTLOADER            := true
QCOM_BOARD_PLATFORMS            += kalama

# Crypto (FBE v2 + Metadata Encryption, TEE KeyMint AIDL v2 + Gatekeeper HIDL 1.0, no Weaver/OMAPI)
BOARD_USES_METADATA_PARTITION     := true
BOARD_USES_QCOM_FBE_DECRYPTION    := true
AERA_INCLUDE_CRYPTO               := true
AERA_INCLUDE_CRYPTO_FBE           := true
AERA_INCLUDE_FBE_METADATA_DECRYPT := true
AERA_USE_FSCRYPT_POLICY           := 2

# Debug, GPU Probe & Native AERA-16 Open-Source HALs
TARGET_USES_LOGD                := true
AERA_INCLUDE_LOGCAT             := true
TARGET_RECOVERY_DEVICE_MODULES  += debuggerd strace aera-gpu-probe \
    vendor.qti.hardware.vibrator.service.oplus \
    libnativewindow libui libdmabufheap libion libhardware_legacy libjsoncpp \
    android.hardware.vibrator-V2-ndk \
    android.hardware.graphics.allocator@2.0 \
    android.hardware.graphics.common-V6-ndk \
    android.hardware.graphics.allocator-V2-ndk
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/debuggerd
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/strace
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/aera-gpu-probe
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/vendor.qti.hardware.vibrator.service.oplus
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/libnativewindow.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/libui.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/libdmabufheap.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/libion.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/libhardware_legacy.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/libjsoncpp.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.vibrator-V2-ndk.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.graphics.allocator@2.0.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.graphics.common-V6-ndk.so
RECOVERY_LIBRARY_SOURCE_FILES   += $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.graphics.allocator-V2-ndk.so

# File systems
TARGET_USERIMAGES_USE_EXT4      := true
TARGET_USERIMAGES_USE_F2FS      := true
TARGET_USES_MKE2FS              := true
RECOVERY_SDCARD_ON_DATA         := true
AERA_USE_DMCTL                  := true
AERA_ENABLE_FS_COMPRESSION      := true
AERA_INCLUDE_NTFS_3G            := true
AERA_NO_EXFAT_FUSE              := true

# Kernel / Boot Header v4 (No kernel inside recovery.img; reuses active ROM boot.img + vendor_boot.img)
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_KERNEL_IMAGE_NAME         := Image
BOARD_BOOT_HEADER_VERSION       := 4
BOARD_KERNEL_BASE               := 0x00000000
BOARD_KERNEL_PAGESIZE           := 4096
BOARD_MKBOOTIMG_ARGS            += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS            += --pagesize $(BOARD_KERNEL_PAGESIZE)
BOARD_RAMDISK_USE_LZ4           := true

# Partitions (strictly 100 MiB recovery partition = 104857600 bytes)
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED  := true
BOARD_RECOVERYIMAGE_PARTITION_SIZE      := 104857600
BOARD_FLASH_BLOCK_SIZE                  := 262144

BOARD_SUPER_PARTITION_SIZE                      := 16642998272
BOARD_SUPER_PARTITION_GROUPS                    := oneplus_dynamic_partitions
BOARD_ONEPLUS_DYNAMIC_PARTITIONS_SIZE           := 16638803968
BOARD_ONEPLUS_DYNAMIC_PARTITIONS_PARTITION_LIST := odm product system system_dlkm system_ext vendor vendor_dlkm

BOARD_ODMIMAGE_FILE_SYSTEM_TYPE     := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE  := erofs
TARGET_COPY_OUT_ODM                 := odm
TARGET_COPY_OUT_VENDOR              := vendor

# Recovery & Fastbootd
TARGET_RECOVERY_FSTAB           := $(DEVICE_PATH)/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT    := RGBX_8888
AERA_INCLUDE_FASTBOOTD          := true
AERA_SKIP_ADDITIONAL_FSTAB      := true
AERA_UI_ADAPTIVE_RESOLUTION     := true

# Tools
AERA_ENABLE_ALL_PARTITION_TOOLS := true
AERA_INCLUDE_7ZA                := true
AERA_INCLUDE_LIBRESETPROP       := true
AERA_INCLUDE_LPDUMP             := true
AERA_INCLUDE_LPTOOLS            := true
AERA_INCLUDE_REPACKTOOLS        := true
AERA_INCLUDE_RESETPROP          := true
AERA_USE_TOOLBOX                := true
AERA_INCLUDE_ZSTD               := true

# Display (OnePlus Ace 3: 1264x2780, 120Hz)
AERA_BRIGHTNESS_PATH            := /sys/class/backlight/panel0-backlight/brightness
AERA_DEFAULT_BRIGHTNESS         := 2048
AERA_MAX_BRIGHTNESS             := 4095
AERA_FRAMERATE                  := 120
AERA_DRM_FIXED_REFRESH_RATE     := 120
AERA_HAS_EDL_MODE               := true
AERA_NO_SCREEN_BLANK            := true
AERA_SCREEN_BLANK_ON_BOOT       := true
AERA_THEME                      := portrait_hdpi
TARGET_USES_VULKAN              := true

# Version & SPL (overridden dynamically at boot by override-spl.sh for both ColorOS & ASCP)
PLATFORM_VERSION                := 99.87.36
PLATFORM_VERSION_LAST_STABLE    := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH         := 2099-12-31
VENDOR_SECURITY_PATCH           := $(PLATFORM_SECURITY_PATCH)
AERA_DEVICE_VERSION             := OnePlus_Ace_3

# Verified Boot (Phase 4 re-signs recovery.img & vbmeta.img against ASCP keys)
BOARD_AVB_ENABLE                := true

# Vibrator (AIDL IVibrator/default provided by vendor.qti.hardware.vibrator.service.oplus)
AERA_SUPPORT_INPUT_AIDL_HAPTICS := true

# Cross-ROM Kernel Module Loading Strategy (3-tier priority):
#   Tier 1: Active ROM vendor_boot (/lib/modules) via AERA_LOAD_VENDOR_BOOT_MODULES=true
#   Tier 2: Active ROM /vendor_dlkm & /system_dlkm (transiently copied to /tmp and immediately unmounted)
#   Tier 3: Bundled prebuilt fallback in /vendor/lib/modules/1.1/ (DO NOT enable AERA_LOAD_PREBUILT_MODULES_AT_FIRST)
TARGET_RECOVERY_QCOM_RTC_FIX            := true
AERA_CUSTOM_CPU_TEMP_PATH               := "/sys/class/thermal/thermal_zone31/temp"
AERA_FL_PATH1                           := /sys/class/leds/led:torch_0
AERA_FL_PATH2                           := /sys/class/leds/led:switch_0
AERA_EXCLUDE_APEX                       := true
AERA_EXCLUDE_DEFAULT_USB_INIT           := true
AERA_DEFAULT_LANGUAGE                   := en
AERA_EXTRA_LANGUAGES                    := true
AERA_LOAD_VENDOR_BOOT_MODULES           := true
AERA_LOAD_VENDOR_MODULES_EXCLUDE_GKI    := true
AERA_LOAD_VENDOR_MODULES                := "oplus_bsp_tp_tcm_S3910.ko oplus_bsp_tp_tcm_oncell.ko synaptics_tcm2.ko oplus_bsp_tp_gt9916.ko oplus_bsp_tp_gt9966.ko oplus_chg_v2.ko adsp_loader_dlkm.ko aw8697.ko msm_kgsl.ko"
AERA_POST_DECRYPT_MODULES               := "cnss_prealloc.ko cnss_nl.ko cnss_utils.ko wlan_firmware_service.ko cnss_plat_ipc_qmi_svc.ko cnss2.ko icnss2.ko qca_cld3_kiwi_v2.ko"
AERA_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
AERA_INPUT_BLACKLIST                    := "hbtp_vm"
