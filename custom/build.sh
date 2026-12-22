#!/bin/sh
# Build one device image from this branch.
# Usage: custom/build.sh <mx5300|mx4200v1|sxr80|sxs80> [make options, e.g. -j8]
#
# 1. feeds.conf pinned to the feed commits of the base release
# 2. feeds update/install, then the nss-packages patch from custom/patches
# 3. files overlay (custom/files/common) and config (custom/configs/common.config
#    plus the device profile, which selects the drivers and board file of the device)
# 4. make download && make
set -e
USAGE="usage: custom/build.sh <mx5300|mx4200v1|sxr80|sxs80> [make options]"
DEV=${1:?$USAGE}
shift
case "$DEV" in
mx5300|mx4200v1) PROFILE=linksys_$DEV ;;
sxr80|sxs80) PROFILE=netgear_$DEV ;;
*) echo "unknown device: $DEV" >&2; echo "$USAGE" >&2; exit 1 ;;
esac
TOP=$(cd "$(dirname "$0")/.." && pwd)
C=$TOP/custom
cd "$TOP"

cp "$C/feeds.conf" feeds.conf
./scripts/feeds update -a
./scripts/feeds install -a

# nss-packages is a feed, so its patch is copied into the feed checkout.
cp "$C"/patches/nss_packages/qca-nss-clients/patches-11.4/*.patch \
	feeds/nss_packages/qca-nss-clients/patches-11.4/

# Patches to the feed's own files (package Makefiles). Skip the ones that are
# already applied, so that build.sh can run again on the same checkout.
for p in "$C"/patches/nss_packages/feed/*.patch; do
	[ -e "$p" ] || continue
	if patch -d feeds/nss_packages -p1 -R -s -f --dry-run < "$p" >/dev/null 2>&1; then
		continue
	fi
	patch -d feeds/nss_packages -p1 -s -f < "$p"
done

rm -rf files
cp -a "$C/files/common" files

{
	cat "$C/configs/common.config"
	echo "CONFIG_TARGET_qualcommax_ipq807x_DEVICE_$PROFILE=y"
} > .config.seed
cp .config.seed .config
make defconfig
# Every line of the seed must survive defconfig.
LOST=$(grep -vxFf .config .config.seed || true)
rm -f .config.seed
[ -z "$LOST" ] || { echo "ERROR: make defconfig changed these settings:" >&2; echo "$LOST" >&2; exit 1; }

make download "$@"
make "$@"
ls -l bin/targets/qualcommax/ipq807x/*"$PROFILE"*
