# OrangeFox build variables for arctic (Redmi A7 Pro, Unisoc T7250 / ums9230).
# Sourced by build/envsetup.sh. Reference: https://wiki.orangefox.tech/dev/build_vars
FDEVICE="arctic"

fox_get_target_device() {
    local chkdev=$(echo "$BASH_SOURCE" | grep -w \"$FDEVICE\")
    if [ -n "$chkdev" ]; then
        FOX_BUILD_DEVICE="$FDEVICE"
    else
        chkdev=$(set | grep BASH_ARGV | grep -w \"$FDEVICE\")
        [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
    fi
}

if [ -z "$1" -a -z "$FOX_BUILD_DEVICE" ]; then
    fox_get_target_device
fi

if [ "$1" = "$FDEVICE" -o "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
    # Partition layout: A/B, Virtual A/B, recovery inside vendor_boot (no recovery partition)
    export FOX_AB_DEVICE=1
    export FOX_VIRTUAL_AB_DEVICE=1
    export FOX_VENDOR_BOOT_RECOVERY=1
    export FOX_RECOVERY_VENDOR_BOOT_PARTITION="/dev/block/by-name/vendor_boot"
    export OF_FORCE_PREBUILT_KERNEL=1
    # Never let OrangeFox rewrite vendor_boot with its own image: ours is the stock vendor_boot
    # with only the recovery swapped (tools/repack-vendor-boot.sh + compare gate)
    export OF_NO_REFLASH_CURRENT_ORANGEFOX=1

    # Default time zone for fresh OrangeFox settings (the owner's zone; OrangeFox default is CET).
    # Change or drop before publishing builds for others.
    export OF_DEFAULT_TIMEZONE="IST-5:30"

    # Flashlight via shim (recovery/root/system/bin/arctic-torch.sh)
    export OF_FLASHLIGHT_ENABLE=1
    export OF_FL_PATH1=/tmp/flashlight

    # Screen: 720x1600, centred punch-hole (stock DisplayCutout: bounds x319-401, y0-74;
    # spec "M 0,0 H -41 V 74 H 41 V 0 H 0 Z"), rounded corners r=86 px
    export OF_SCREEN_H=2400        # theme units (1080-wide grid): 720x1600 = 1080x2400. 1600 squashed the layout (buttons over the navbar)
    export OF_STATUS_H=111        # punch-hole bottom y=74 px real = 111 theme units (x1.5)
    export OF_CLOCK_POS=1             # centre cutout: clock left/right only (no centre option)
    export OF_STATUS_INDENT_LEFT=48   # rounded corner r=86 cuts ~37 px at y=15 (top of the digits); 24 clipped the clock
    export OF_STATUS_INDENT_RIGHT=48
    export OF_ALLOW_DISABLE_NAVBAR=0

    # Tools
    export FOX_USE_BASH_SHELL=1
    export FOX_ASH_IS_BASH=1
    export FOX_USE_TAR_BINARY=1
    export FOX_USE_SED_BINARY=1
    export FOX_USE_XZ_UTILS=1
    export FOX_USE_LZ4_BINARY=1
    export FOX_USE_ZSTD_BINARY=1
    export FOX_ENABLE_APP_MANAGER=1
    export FOX_DELETE_AROMAFM=1
else
    if [ -z "$FOX_BUILD_DEVICE" -a -z "$BASH_SOURCE" ]; then
        echo "I: This script requires bash. Not processing the $FDEVICE $(basename $0)"
    fi
fi
