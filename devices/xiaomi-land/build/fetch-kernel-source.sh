#!/bin/sh
# Fetch the pinned kernel from its canonical Git host rather than GitHub's
# rate-limited archive CDN, and seed pmbootstrap's source cache reproducibly.
#   fetch-kernel-source.sh <pmbootstrap-work-dir>
set -eu

WORK=$1
TAG=v7.1.3-r1
RELEASE=7.1.3-r1
COMMIT=50f9719b10cef792432485b0139fbcb913316e07
ORIGIN=https://codeberg.org/msm89x7-mainline/linux.git
PKG=linux-postmarketos-qcom-msm89x7
ARCHIVE="$PKG-$TAG.tar.gz"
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

if [ "$(git -C "$SRC" rev-parse -q --verify "refs/tags/$TAG^{commit}" 2>/dev/null || true)" != "$COMMIT" ]; then
	git -C "$SRC" fetch --depth 1 "$ORIGIN" "+refs/tags/$TAG:refs/tags/$TAG"
fi
[ "$(git -C "$SRC" rev-parse -q --verify "refs/tags/$TAG^{commit}")" = "$COMMIT" ]

trap 'rm -f "$TAR" "$TMP"' EXIT HUP INT TERM
git -C "$SRC" archive --format=tar --prefix="linux-$RELEASE/" --output="$TAR" "$COMMIT"
gzip -n -c "$TAR" > "$TMP"
gzip -t "$TMP"
LAND_DTS="linux-$RELEASE/arch/arm64/boot/dts/qcom/msm8937-xiaomi-land.dts"
if ! tar -tzf "$TMP" | grep -Fx "$LAND_DTS" >/dev/null; then
	printf 'Missing expected land DTS: %s\n' "$LAND_DTS" >&2
	exit 1
fi
mv "$TMP" "$DIST/$ARCHIVE"
printf 'Prepared pinned kernel source: %s (tag %s, commit %s)\n' \
	"$DIST/$ARCHIVE" "$TAG" "$COMMIT"
