#!/system/bin/sh
# Set sys.usb.controller to the UDC that actually exists (Android: musb-hdrc.1.auto,
# stock vendor build.prop says musb-hdrc.0.auto, so don't hardcode). Waits up to 10 s.
i=0
while [ $i -lt 20 ]; do
    for u in /sys/class/udc/*; do
        [ -e "$u" ] && { setprop sys.usb.controller "${u##*/}"; exit 0; }
    done
    sleep 0.5; i=$((i + 1))
done
exit 1
