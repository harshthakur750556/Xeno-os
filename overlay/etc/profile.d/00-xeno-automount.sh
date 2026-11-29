# Auto-mount pseudo-filesystems in chroot if executed as root
if [ "$(id -u)" -eq 0 ]; then
    [ ! -d /proc/1 ] && mount -t proc proc /proc 2>/dev/null || true
    [ ! -d /sys/class ] && mount -t sysfs sysfs /sys 2>/dev/null || true
    [ ! -e /dev/null ] && mount -t devtmpfs udev /dev 2>/dev/null || true
fi
