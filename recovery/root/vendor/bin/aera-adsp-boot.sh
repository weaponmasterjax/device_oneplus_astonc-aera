#!/system/bin/sh
#
# Adaptive ADSP/PMIC firmware boot trigger for SM8550 (ASCP & ColorOS)
# IMPORTANT: NEVER write to /sys/kernel/boot_adsp/ssr on SM8550 — that invokes
# rproc_shutdown() in adsp-loader.c and panics the kernel into CrashDump (05c6:900e).
# Wait for /sys/kernel/boot_adsp/boot to appear, trigger it ONCE, then passively poll battery.
#

export PATH=/system/bin:/sbin:/vendor/bin
SCRIPTNAME="aera-adsp-boot"
log() {
	echo "I:$SCRIPTNAME: $1" >> /tmp/recovery.log 2>/dev/null
}

SLOT=$(getprop ro.boot.slot_suffix)
MODEM_BLK="/dev/block/bootdevice/by-name/modem${SLOT}"

mkdir -p /firmware
if [ ! -d /firmware/image ] && [ -e "$MODEM_BLK" ]; then
	mount -t vfat -o ro "$MODEM_BLK" /firmware 2>/dev/null && log "Mounted $MODEM_BLK on /firmware"
fi

if [ ! -L /vendor/firmware_mnt ] && [ ! -d /vendor/firmware_mnt/image ]; then
	rm -rf /vendor/firmware_mnt 2>/dev/null
	ln -sf /firmware /vendor/firmware_mnt 2>/dev/null
fi

# Wait up to 10s for adsp_loader_dlkm sysfs node to appear
BOOT_NODE="/sys/kernel/boot_adsp/boot"
for i in 1 2 3 4 5 6 7 8 9 10; do
	[ -e "$BOOT_NODE" ] && break
	sleep 1
done

if [ -e "$BOOT_NODE" ]; then
	echo 1 > "$BOOT_NODE" 2>/dev/null
	log "Triggered $BOOT_NODE once"
else
	log "WARN: $BOOT_NODE not present after 10s"
fi

# Passively wait up to 8s for battery capacity sysfs to come online
for i in 1 2 3 4 5 6 7 8; do
	if [ -r /sys/class/power_supply/battery/capacity ]; then
		log "ADSP & battery ready (${i}s, $(cat /sys/class/power_supply/battery/capacity 2>/dev/null)%)"
		exit 0
	fi
	sleep 1
done

log "Finished waiting for battery sysfs (still initializing)"
exit 0
