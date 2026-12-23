#!/bin/sh
# build-apk.sh [version] : builds luci-app-tempmonitor-<version>.apk, French included.
# SDK = OpenWrt SDK folder (provides apk and po2lmo).
set -e
V=${1:-1.1.1-r2}; S=$(cd "$(dirname "$0")" && pwd); K=${SDK:-/root/openwrt/sdk}
N=luci-app-tempmonitor; W=$(mktemp -d); R=$W/root; L=$R/lib/apk/packages
cp -r "$S/root" "$R"; mkdir -p "$R/www" "$L" "$R/usr/lib/lua/luci/i18n"
cp -r "$S/htdocs/." "$R/www/"
cp "$S"/packaging/apk/$N.* "$L/"; cp "$S"/scripts/apk-* "$W/"
cp "$S/po/fr/tempmonitor.po" "$W/fr.po"
find "$W" -type f -exec sed -i 's/\r$//' {} +
$K/staging_dir/hostpkg/bin/po2lmo "$W/fr.po" "$R/usr/lib/lua/luci/i18n/tempmonitor.fr.lmo"
printf '/etc/config/tempmonitor %s\n' "$(sha256sum "$R/etc/config/tempmonitor" | cut -d' ' -f1)" > "$L/$N.conffiles_static"
chown -R 0:0 "$W"; find "$R" -type d -exec chmod 755 {} +; find "$R" -type f -exec chmod 644 {} +
chmod 755 "$R/etc/uci-defaults/95_luci-tempmonitor" "$R/usr/libexec/collectd/tempmonitor" "$W"/apk-*
$K/staging_dir/host/bin/apk mkpkg --info "name:$N" --info "version:$V" --info "arch:noarch" --info "license:MIT" \
 --info "description:LuCI CPU and Wi-Fi temperature monitor with persistent graph timespan" \
 --info "origin:$N" --info "maintainer:Alfly-Alyx" --info "url:https://github.com/Alfly-Alyx/$N" \
 --info "depends:collectd-mod-exec luci-app-statistics luci-base" --info "provides:$N-any" --info "tags:openwrt:section=luci" \
 --script "post-install:$W/apk-post-install" --script "post-upgrade:$W/apk-post-upgrade" \
 --script "pre-deinstall:$W/apk-pre-deinstall" --script "post-deinstall:$W/apk-post-deinstall" \
 --files "$R" --output "$S/$N-$V.apk"
rm -r "$W"
