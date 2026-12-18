#!/bin/sh
# Fetch the pinned kernel from its canonical Git host rather than GitHub's
# rate-limited archive CDN, and seed pmbootstrap's source cache reproducibly.
#   fetch-kernel-source.sh <pmbootstrap-work-dir>
set -eu

WORK=$1
COMMIT=01a794b0ae1f6237ed29177dd8838d322cfe90db
ORIGIN=https://codeberg.org/msm89x7-mainline/linux.git
PKG=linux-postmarketos-qcom-msm89x7
ARCHIVE="$PKG-$COMMIT.tar.gz"
DIST="$WORK/cache_distfiles"
SRC="$WORK/cache_git/msm89x7-mainline-linux"
TAR="$DIST/.$PKG-$$.tar"
TMP="$DIST/.$ARCHIVE-$$.tmp"

mkdir -p "$DIST"

if [ -s "$DIST/$ARCHIVE" ]; then
	if gzip -t "$DIST/$ARCHIVE" 2>/dev/null; then
		printf 'Using cached %s\n' "$DIST/$ARCHIVE"
		exit 0
	fi
	rm -f "$DIST/$ARCHIVE"
fi

if [ ! -d "$SRC/.git" ]; then
	mkdir -p "$SRC"
	git init -q "$SRC"
fi

if ! git -C "$SRC" cat-file -e "$COMMIT^{commit}" 2>/dev/null; then
	git -C "$SRC" fetch --depth 1 "$ORIGIN" "$COMMIT"
fi
[ "$(git -C "$SRC" cat-file -t "$COMMIT")" = commit ]

trap 'rm -f "$TAR" "$TMP"' EXIT HUP INT TERM
git -C "$SRC" archive --format=tar --prefix="linux-$COMMIT/" --output="$TAR" "$COMMIT"
gzip -n -c "$TAR" > "$TMP"
gzip -t "$TMP"
tar -tzf "$TMP" | grep -Fxq "linux-$COMMIT/arch/arm64/boot/dts/qcom/msm8937-xiaomi-land.dts"
mv "$TMP" "$DIST/$ARCHIVE"
printf 'Prepared pinned kernel source: %s\n' "$DIST/$ARCHIVE"
