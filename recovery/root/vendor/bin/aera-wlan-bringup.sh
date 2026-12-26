#!/system/bin/sh
#
# Cross-ROM Wi-Fi bring-up for SM8550 Kiwi v2 (astonc / OnePlus Ace 3 & 12R)
# - If active ROM /vendor_dlkm modules were already loaded by KernelModuleLoader, keep them.
# - Otherwise (e.g. wiped super or empty vendor_dlkm), fallback-load bundled /vendor/lib/modules/1.1/*.ko.
# - Probe CNSS fs_ready sysfs node across both ASCP (/sys/kernel/cnss/fs_ready) and Stock paths.
#

export PATH=/system/bin:/sbin:/vendor/bin
SCRIPTNAME="aera-wlan-bringup"
FALLBACK_DIR="/vendor/lib/modules/1.1"

log() {
	echo "I:$SCRIPTNAME: $1" >> /dev/kmsg 2>/dev/null
	echo "I:$SCRIPTNAME: $1" >> /tmp/recovery.log 2>/dev/null
}

is_loaded() {
	modname=$(echo "$1" | sed 's/\.ko$//; s/-/_/g')
	grep -q "^${modname} " /proc/modules 2>/dev/null
}

# Tier 3 fallback: only insmod bundled Wi-Fi .ko if active ROM driver is not already loaded
if ! is_loaded "qca_cld3_kiwi_v2" && ! is_loaded "qca_cld3_kiwi"; then
	log "Active ROM WLAN driver not loaded; attempting Tier-3 fallback from $FALLBACK_DIR"
	for mod in \
		cfg80211.ko \
		mac80211.ko \
		cnss_prealloc.ko \
		cnss_nl.ko \
		cnss_utils.ko \
		wlan_firmware_service.ko \
		cnss_plat_ipc_qmi_svc.ko \
		cnss2.ko \
		icnss2.ko \
		qca_cld3_kiwi_v2.ko; do
		if is_loaded "$mod"; then
			continue
		fi
		if [ -f "$FALLBACK_DIR/$mod" ]; then
			insmod "$FALLBACK_DIR/$mod" 2>/dev/null && log "Fallback loaded $mod" || log "Fallback insmod skipped/failed: $mod"
		fi
	done
fi

# Ensure WLAN SSR is enabled (covers Tier-3 fallback cnss2.ko load too)
if [ -e /sys/kernel/cnss/recovery ]; then
	echo 1 > /sys/kernel/cnss/recovery 2>/dev/null
fi

# Adaptive CNSS fs_ready trigger (ASCP & ColorOS 14/15/16)
TRIGGERED=0
for node in /sys/kernel/cnss/fs_ready /sys/devices/platform/soc/*.qcom,cnss-*/fs_ready; do
	if [ -e "$node" ]; then
		chmod 222 "$node" 2>/dev/null
		echo 1 > "$node" 2>/dev/null && log "Triggered $node"
		TRIGGERED=1
	fi
done

if [ "$TRIGGERED" = "0" ]; then
	log "No CNSS fs_ready sysfs node found"
fi

# Wait up to 30s for wlan0 netdev
i=0
while [ "$i" -lt 30 ]; do
	if [ -e /sys/class/net/wlan0 ]; then
		setprop wifi.driver.ready true
		log "wlan0 ready after ${i}s"
		exit 0
	fi
	sleep 1
	i=$((i + 1))
done

log "Timed out waiting for /sys/class/net/wlan0"
exit 1
