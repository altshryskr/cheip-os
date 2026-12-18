#!/bin/sh
# Stage the pinned land device and MSM89x7 kernel packages in a pmaports tree.
#   prepare-aports.sh <pmaports-dir> <repo-dir>
set -eu

PMA=$1
REPO=$2
DEV="$REPO/devices/xiaomi-land"

[ -n "$PMA" ] && [ "$PMA" != / ]
[ -d "$PMA/device/testing" ]
[ -d "$DEV/pmaports" ]

for pkg in device-xiaomi-land linux-postmarketos-qcom-msm89x7; do
	src="$DEV/pmaports/$pkg"
	dst="$PMA/device/testing/$pkg"
	[ -f "$src/APKBUILD" ]
	rm -rf "$dst"
	cp -R "$src" "$dst"
done
