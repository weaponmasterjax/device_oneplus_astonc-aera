#!/system/bin/sh
#
# Adaptive ADSP/PMIC firmware boot trigger for SM8550 (ASCP & ColorOS)
# IMPORTANT: NEVER write to /sys/kernel/boot_adsp/ssr on SM8550 — that invokes
# rproc_shutdown() in adsp-loader.c and panics the kernel into CrashDump (05c6:900e).
# Handles the boot-time /vendor unmount race with override-spl.sh by checking
# remoteproc state and only writing boot_adsp/boot while ADSP is still offline.
#

export PATH=/system/bin:/sbin:/vendor/bin
SCRIPTNAME="aera-adsp-boot"
log() {
	echo "I:$SCRIPTNAME: $1" >> /dev/kmsg 2>/dev/null
	echo "I:$SCRIPTNAME: $1" >> /tmp/recovery.log 2>/dev/null
}

SLOT=$(getprop ro.boot.slot_suffix)
MODEM_BLK="/dev/block/bootdevice/by-name/modem${SLOT}"
BOOT_NODE="/sys/kernel/boot_adsp/boot"

find_adsp_rproc() {
	for r in /sys/class/remoteproc/remoteproc*; do
		[ -r "$r/name" ] || continue
		case "$(cat "$r/name" 2>/dev/null)" in
			*adsp*) echo "$r"; return 0 ;;
		esac
	done
	return 1
}

ensure_firmware_link() {
	mkdir -p /firmware
	if [ ! -d /firmware/image ] && [ -e "$MODEM_BLK" ]; then
		mount -t vfat -o ro "$MODEM_BLK" /firmware 2>/dev/null && log "Mounted $MODEM_BLK on /firmware"
	fi
	if [ ! -d /vendor/firmware_mnt/image ]; then
		rm -rf /vendor/firmware_mnt 2>/dev/null
		ln -sf /firmware /vendor/firmware_mnt 2>/dev/null
	fi
}

# Wait briefly so override-spl.sh finishes its /vendor unmount before ADSP firmware fetch
sleep 1

# Wait up to 15s for adsp_loader_dlkm sysfs node to appear
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do
	[ -e "$BOOT_NODE" ] && break
	sleep 1
done

if [ ! -e "$BOOT_NODE" ]; then
	log "WARN: $BOOT_NODE not present after 15s"
	exit 0
fi

ADSP_RPROC=$(find_adsp_rproc)

# Trigger boot_adsp/boot only while ADSP is offline (max 3 attempts, 3s apart)
for attempt in 1 2 3; do
	if [ -r /sys/class/power_supply/battery/capacity ]; then
		log "ADSP & battery already ready ($(cat /sys/class/power_supply/battery/capacity 2>/dev/null)%)"
		exit 0
	fi

	ensure_firmware_link

	STATE=""
	[ -n "$ADSP_RPROC" ] && STATE=$(cat "$ADSP_RPROC/state" 2>/dev/null)
	if [ "$STATE" != "running" ]; then
		echo 1 > "$BOOT_NODE" 2>/dev/null
		log "Triggered $BOOT_NODE (attempt $attempt, rproc_state=${STATE:-unknown})"
	fi

	for w in 1 2 3; do
		if [ -r /sys/class/power_supply/battery/capacity ]; then
			log "ADSP & battery ready on attempt $attempt (${w}s, $(cat /sys/class/power_supply/battery/capacity 2>/dev/null)%)"
			exit 0
		fi
		sleep 1
	done
done

log "Finished ADSP boot attempts (rproc_state=$(cat "$ADSP_RPROC/state" 2>/dev/null))"
exit 0
