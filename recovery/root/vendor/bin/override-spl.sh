#!/system/bin/sh
#
# Dynamically align OS version & security patch props from active slot's /vendor & /system
# Ensures KeyMint FBE v2 decryption works across ColorOS 14/15/16 and Pixelify-AOSP 16/17.
#

export PATH=/system/bin:/sbin:/vendor/bin
SCRIPTNAME="override-spl.sh"

log() {
	echo "I:$SCRIPTNAME: $1" >> /dev/kmsg 2>/dev/null
	echo "I:$SCRIPTNAME: $1" >> /tmp/recovery.log 2>/dev/null
}

finish() {
	setprop crypto.ready 1
	log "crypto.ready=1"
	exit 0
}

FASTBOOTD_PROP=$(getprop ro.twrp.fastbootd)
if [ "$FASTBOOTD_PROP" = "1" ]; then
	log "Detected fastbootd (ro.twrp.fastbootd=1), skipping SPL override."
	exit 0
fi

SLOT=$(getprop ro.boot.slot_suffix)
if [ "$SLOT" = "_a" ]; then
	DYNAMICVEN="/dev/block/mapper/vendor_a"
	DYNAMICSYS="/dev/block/mapper/system_a"
elif [ "$SLOT" = "_b" ]; then
	DYNAMICVEN="/dev/block/mapper/vendor_b"
	DYNAMICSYS="/dev/block/mapper/system_b"
else
	log "No active A/B slot suffix detected, falling back to default props."
	finish
fi

log "Active slot detected: $SLOT"

umount -f -l /system 2>/dev/null
umount -f -l /system_root 2>/dev/null
umount -f -l /vendor 2>/dev/null

mount_ro_auto() {
	blk="$1"
	mnt="$2"
	for retry in 1 2 3 4 5; do
		[ -e "$blk" ] || { sleep 0.5; continue; }
		mount -o ro "$blk" "$mnt" 2>/dev/null && return 0
		mount -t erofs -o ro "$blk" "$mnt" 2>/dev/null && return 0
		mount -t ext4 -o ro "$blk" "$mnt" 2>/dev/null && return 0
		sleep 0.5
	done
	return 1
}

override_from_partition() {
	mnt="$1"
	blk="$2"
	shift 2
	mkdir -p "$mnt" || return 1
	if ! mount_ro_auto "$blk" "$mnt"; then
		log "Failed to mount $blk on $mnt"
		rm -rf "$mnt"
		return 1
	fi

	for prop in "$@"; do
		val=$(find "$mnt" -maxdepth 3 -name "build.prop" -type f -exec grep -m1 "^${prop}=" {} \; 2>/dev/null | head -n1 | cut -d'=' -f2)
		if [ -n "$val" ]; then
			resetprop "$prop" "$val"
			log "Override $prop=$val"
		else
			log "Property $prop not found in $mnt"
		fi
	done

	umount -f -l "$mnt" 2>/dev/null
	rm -rf "$mnt"
	return 0
}

override_from_partition "/vendor_temp" "$DYNAMICVEN" "ro.vendor.build.security_patch"
override_from_partition "/system_temp" "$DYNAMICSYS" "ro.build.version.security_patch" "ro.build.version.release"

finish
