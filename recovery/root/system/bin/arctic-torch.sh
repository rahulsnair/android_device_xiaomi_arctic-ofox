#!/system/bin/sh
# Torch shim for OrangeFox's flashlight button (OF_FL_PATH1=/tmp/flashlight).
# OrangeFox toggles a LED-class "brightness" file (writes max_brightness or 0); this phone's
# rear flash is an AW3641 behind Unisoc's sprd_flash misc node instead:
#   echo 0x02 > /sys/class/misc/sprd_flash/test  -> torch on (cmd 2, LED 0)
#   echo 0x01 > /sys/class/misc/sprd_flash/test  -> off (0x00 did not switch it off)
# (verified on the device 2026-12-07; needs flash_ic_aw3641.ko loaded)
D=/tmp/flashlight
N=/sys/class/misc/sprd_flash/test
mkdir -p $D
printf 1 > $D/max_brightness
printf 0 > $D/brightness
last=0
while true; do
    cur=$(cat $D/brightness 2>/dev/null)
    if [ "$cur" != "$last" ]; then
        if [ "$cur" = "0" ]; then echo 0x01 > $N; else echo 0x02 > $N; fi
        last=$cur
    fi
    sleep 0.3
done
