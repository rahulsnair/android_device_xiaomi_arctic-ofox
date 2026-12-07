#!/system/bin/sh
# Trusty keymint binds keys to ro.build.version.release (+ the security patch props).
# OrangeFox's foxstart.sh overwrites ro.build.version.release with the VENDOR release
# (13: this phone's vendor is Android 13 based), but stock Android reports 16 and its keys
# carry os_version 16; keymint would treat 13 as a downgrade and refuse them.
# foxstart runs only after the GUI is up (i.e. after the boot-time decryption), so: make sure
# the value is right, let keymint start right away (arctic.tee.props_ok=1), then keep restoring it.
want=$(grep -m1 '^ro.build.version.release=' /prop.default | cut -d= -f2)
[ -n "$want" ] || want=16
RP=/system/bin/resetprop
fix() {
    cur=$(getprop ro.build.version.release)
    if [ "$cur" != "$want" ]; then
        $RP ro.build.version.release "$want"
        log -t arctic-tee "ro.build.version.release: $cur -> $want"
    fi
}
fix
if [ "$(getprop ro.build.version.release)" = "$want" ]; then
    setprop arctic.tee.props_ok 1
else
    log -t arctic-tee "could not set ro.build.version.release=$want; keymint NOT started"
    exit 1
fi
while true; do sleep 3; fix; done
