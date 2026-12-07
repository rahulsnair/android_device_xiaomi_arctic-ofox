#!/system/bin/sh
# The /data/vendor storage proxies need the device-encrypted part of /data readable.
for _ in $(seq 1 180); do
    if [ -d /data/vendor/sprd_ss ]; then
        setprop arctic.data_vendor.ready 1
        exit 0
    fi
    sleep 1
done
exit 1
