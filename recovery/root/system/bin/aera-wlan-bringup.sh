#!/system/bin/sh
#
# Cross-ROM Wi-Fi bring-up for SM8550 Kiwi v2 (astonc / OnePlus Ace 3 & 12R)
# Priority:
#   1. Already loaded by KernelModuleLoader (post-decrypt)
#   2. Active ROM staged modules in /tmp/post_decrypt_modules (Tier 2 — works even pre-decrypt!)
#   3. Bundled prebuilt fallback in /vendor/lib/modules/1.1 (Tier 3)
#

export PATH=/system/bin:/sbin:/vendor/bin
SCRIPTNAME="aera-wlan-bringup"
STAGED_DIR="/tmp/post_decrypt_modules"
FALLBACK_DIR="/vendor/lib/modules/1.1"

log() {
	echo "I:$SCRIPTNAME: $1" >> /dev/kmsg 2>/dev/null
	echo "I:$SCRIPTNAME: $1" >> /tmp/recovery.log 2>/dev/null
}

is_loaded() {
	modname=$(echo "$1" | sed 's/\.ko$//; s/-/_/g')
	grep -q "^${modname} " /proc/modules 2>/dev/null
}

# Ensure cnss-daemon & wpa_cli socket directories always exist (even when /data is not mounted)
mkdir -p /data/vendor/wifi/sockets /data/vendor/wifi/wpa/sockets /tmp/recovery/sockets 2>/dev/null
chmod 0777 /data/vendor /data/vendor/wifi /data/vendor/wifi/sockets /data/vendor/wifi/wpa /data/vendor/wifi/wpa/sockets /tmp/recovery /tmp/recovery/sockets 2>/dev/null

# Fast path if wlan0 is already up
if [ -e /sys/class/net/wlan0 ]; then
	setprop wifi.driver.ready true
	exit 0
fi

# Load Kiwi v2 WLAN modules if not already loaded (Tier 2 staged first, then Tier 3 fallback)
if ! is_loaded "qca_cld3_kiwi_v2" && ! is_loaded "qca_cld3_kiwi"; then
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
		if [ -f "$STAGED_DIR/$mod" ]; then
			insmod "$STAGED_DIR/$mod" 2>/dev/null && log "Loaded staged $mod" && continue
		fi
		if [ -f "$FALLBACK_DIR/$mod" ]; then
			insmod "$FALLBACK_DIR/$mod" 2>/dev/null && log "Fallback loaded $mod" || log "Skipped/failed $mod"
		fi
	done
fi

# Ensure cnss-daemon is running now that /data/vendor/wifi/sockets exists
if ! pidof cnss-daemon >/dev/null 2>&1; then
	start vendor.cnss-daemon 2>/dev/null
	sleep 1
fi

# Ensure WLAN SSR is enabled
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
