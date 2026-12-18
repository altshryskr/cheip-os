#!/bin/sh
# Build the pinned land kernel and device package, not the shared Cheip shell.
#   build.sh <pmaports-dir> <repo-dir>
set -eu

sh "$2/devices/xiaomi-land/build/prepare-aports.sh" "$1" "$2"
sh "$2/devices/xiaomi-land/build/fetch-kernel-source.sh" "$(pmbootstrap config work)"
pmbootstrap config device xiaomi-land
pmbootstrap checksum linux-postmarketos-qcom-msm89x7 device-xiaomi-land
# Build these exact definitions even when a remote repository is newer.
pmbootstrap -y build --force --arch aarch64 linux-postmarketos-qcom-msm89x7 device-xiaomi-land
