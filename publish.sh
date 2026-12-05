#!/bin/sh
# Publish the built jackpotlte packages to this repo.
# Needs root for the Alpine chroot (apk index + abuild-sign).
#
#   sudo SRC=/var/tmp/pmb-work/packages/edge/aarch64 \
#        ABUILD_KEY=/var/tmp/pmb-work/config_abuild/pmos@local-6b13d0a3.rsa \
#        ./publish.sh
set -eu
R=$(cd "$(dirname "$0")" && pwd)
SRC=${SRC:?set SRC to the pmbootstrap packages dir}
KEY=${ABUILD_KEY:?set ABUILD_KEY to the abuild private key}
CHROOT=${CHROOT:-/var/tmp/pmb-work/chroot_native}
TMP="$CHROOT/tmp/apkrepo"
KEYNAME=$(basename "$KEY")

rm -rf "$TMP"; mkdir -p "$TMP"
for p in linux-samsung-jackpotlte device-samsung-jackpotlte firmware-samsung-jackpotlte; do
	cp "$SRC/$p"-*.apk "$TMP"/ 2>/dev/null || true
done
cp "$KEY" "$TMP/$KEYNAME"

chroot "$CHROOT" /bin/sh -c \
	"cd /tmp/apkrepo && /sbin/apk index -o APKINDEX.tar.gz ./*.apk && /usr/bin/abuild-sign -k $KEYNAME APKINDEX.tar.gz"

mkdir -p "$R/aarch64"
cp "$TMP"/*.apk "$TMP"/APKINDEX.tar.gz "$R/aarch64/"
cp "$KEY.pub" "$R/$KEYNAME.pub"
rm -rf "$TMP"

OWNER=${SUDO_USER:-$(id -un)}
chown -R "$OWNER" "$R/aarch64" "$R/$KEYNAME.pub"

cd "$R"
git add -A
git commit -m "apk: publish $(date +%F)"
git push