# luci-app-tempmonitor

**English** | [Français](README.fr.md)

`luci-app-tempmonitor` collects the CPU and Wi-Fi chip temperatures exposed by
Linux through `hwmon` or `thermal_zone`, then feeds them to `collectd`. The
graphs are shown under **Statistics → Graphs → Temperatures**.

The graph view offers the **2 hours**, **1 day**, **1 week**, **1 month** and
**1 year** timespans. The choice made with "Display timespan" is stored in
`luci_statistics.rrdtool.default_timespan`, so it stays selected after logging
out of LuCI or rebooting the router. This fix applies to every
`luci-app-statistics` graph, not only to temperatures.

The package was designed for the Banana Pi BPI-R3 (`mediatek/filogic`, OpenWrt
25.12), but it contains no board-specific path list. It discovers the sensors
at each collection run and therefore also works on other OpenWrt devices that
expose their temperatures through sysfs.

The LuCI interface is available in English and French.

## Supported sensors

- CPU/SoC: `hwmon` names or thermal zones containing, among others, `cpu`,
  `soc`, `package`, `coretemp` or `k10temp`;
- Wi-Fi: drivers and names containing, among others, `wifi`, `wlan`, `phy`,
  `mt76`, `mt79`, `ath`, `iwlwifi`, `brcm` or `rtl`;
- other `hwmon` sensors, optionally.

The collector uses the standard collectd `temperature` type. It loads no kernel
module, does not write to sysfs and does not act on the device's thermal
control.

## Building

Copy the repository into the OpenWrt SDK, for example under
`package/luci-app-tempmonitor`, then run:

```sh
make menuconfig
# select LuCI > Applications > luci-app-tempmonitor
make package/luci-app-tempmonitor/compile V=s
```

The resulting package is architecture-independent (`all`/`noarch`). OpenWrt
releases using `opkg` produce an `.ipk`; releases using APK produce an `.apk`.

## Settings

The **Statistics → Temperatures** page lets you set:

- global enable;
- the collection interval (30 seconds by default);
- CPU collection;
- Wi-Fi collection;
- optional collection of other `hwmon` sensors.

The same values are available in `/etc/config/tempmonitor`.

Timespan persistence only replaces the action of the **Statistics → Graphs**
page. No file owned by `luci-app-statistics` is overwritten: uninstalling this
package automatically restores the original page. Uninstalling also removes the
`luci_statistics.tempmonitor` entry, restores the previous state of the
collectd `exec` plugin if it is no longer used, then restarts
`luci_statistics`.

The Tempmonitor view delegates its rendering to the view installed by
`luci-app-statistics`, then only adds persistence. It therefore benefits from
regular Statistics updates without copying its code.

## Diagnostics

To check sensor discovery without waiting for collectd:

```sh
/usr/libexec/collectd/tempmonitor --once
```

Each `PUTVAL` line matches one temperature found. After installation, the RRD
files are created at the first collection run in the directory configured by
`luci-app-statistics` (usually `/tmp/rrd`).
