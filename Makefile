include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-tempmonitor
PKG_VERSION:=1.1.1
PKG_RELEASE:=2

PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE
PKG_MAINTAINER:=Alfly-Alyx

LUCI_TITLE:=LuCI CPU and Wi-Fi Temperature Monitor
LUCI_DESCRIPTION:=Collects CPU and Wi-Fi chip temperatures, displays them in LuCI Statistics and remembers the selected graph timespan.
LUCI_DEPENDS:=+luci-base +luci-app-statistics +collectd-mod-exec
LUCI_PKGARCH:=all

define Package/$(PKG_NAME)/conffiles
/etc/config/tempmonitor
endef

define Build/Prepare/luci-app-tempmonitor
	chmod 0755 $(PKG_BUILD_DIR)/root/usr/libexec/collectd/tempmonitor
endef

define Package/$(PKG_NAME)/postrm
#!/bin/sh

if [ -z "$$IPKG_INSTROOT" ] && command -v uci >/dev/null 2>&1; then
	previous_enable="$$(uci -q get luci_statistics.tempmonitor._previous_exec_enable)"
	uci -q delete luci_statistics.tempmonitor

	remaining_inputs="$$(uci -q show luci_statistics | grep '=collectd_exec_input$$' | head -n 1)"
	if [ -z "$$remaining_inputs" ] && [ -n "$$previous_enable" ]; then
		uci -q set luci_statistics.collectd_exec.enable="$$previous_enable"
	fi

	uci -q commit luci_statistics
	rm -f /tmp/luci-indexcache
	rm -rf /tmp/luci-modulecache/

	if [ -x /etc/init.d/luci_statistics ]; then
		/etc/init.d/luci_statistics restart >/dev/null 2>&1 || true
	fi
fi

exit 0
endef

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
