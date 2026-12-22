# OpenWrt 25.12.7 with NSS for Linksys MX5300, MX4200v1 and Netgear SXR80, SXS80

**A personal custom build, not an official OpenWrt release.** It is not
supported by the OpenWrt project or by the authors of the NSS patches it uses
(qosmio and others). It contains bug fixes and setting changes that improve the
performance and stability of mesh access points and Internet routers with NSS
offload enabled, plus a small number of packages that I need in my environment.
It is made for my own devices and published in case it is useful to others.

- **Latest images: r6**
  ([custom-v25.12.7-nss-r6](https://github.com/nanotech17/openwrt-qualcommax-nss/releases/tag/custom-v25.12.7-nss-r6)).
  All versions are on the
  [Releases page](https://github.com/nanotech17/openwrt-qualcommax-nss/releases).
  Do not use r1 on a device that uses 802.11s mesh.
- What this build changes, the test results and how to build it:
  [`custom/README.md`](custom/README.md).
- Based on the `25.12-nss` branch of
  [qosmio/openwrt-ipq](https://github.com/qosmio/openwrt-ipq), rebased onto
  OpenWrt `v25.12.7`. Up to r5 it was based on `v25.12.6`, on the branch
  `custom/v25.12.6-nss`. The README of qosmio/openwrt-ipq is kept as
  [`README.qosmio.md`](README.qosmio.md) for its background on NSS. Its
  Quickstart, branch list and contact details are qosmio's and do not apply to
  this build.

## Which file to use

For the first installation, follow the OpenWrt page of your device:
[MX5300](https://openwrt.org/toh/linksys/mx5300),
[MX4200 v1 and v2](https://openwrt.org/toh/linksys/mx4200_v1_and_v2),
[SXR80](https://openwrt.org/toh/netgear/sxr80),
[SXS80](https://openwrt.org/toh/netgear/sxs80).

| Device | From the stock firmware (first installation) | From OpenWrt (`sysupgrade`) |
|---|---|---|
| Linksys MX5300 | `...-linksys_mx5300-squashfs-factory.bin` (firmware update page of the Linksys web UI) | `...-linksys_mx5300-squashfs-sysupgrade.bin` |
| Linksys MX4200 **v1** | `...-linksys_mx4200v1-squashfs-factory.bin` (firmware update page of the Linksys web UI) | `...-linksys_mx4200v1-squashfs-sysupgrade.bin` |
| Netgear SXR80 | See the OpenWrt page | `...-netgear_sxr80-squashfs-sysupgrade.bin` |
| Netgear SXS80 | See the OpenWrt page | `...-netgear_sxs80-squashfs-sysupgrade.bin` |

All file names start with `openwrt-qualcommax-ipq807x-`. Check the sha256
against `sha256sums` in the release.

## Before installing

- **MX4200: v1 only.** These images are for the MX4200 v1. The v2 has a
  different memory layout and radio calibration and needs the
  `linksys_mx4200v2` images, which this build does not provide. According to
  the OpenWrt forum, the 4th character of the serial number on the label is `1`
  on a v1 and `2` on a v2. After installation, a v2 reports about 1 GB of
  RAM and a v1 about 512 MB. The stock firmware accepting an image does not
  prove that the image fits the device.
- **MX5300 and MX4200v1** have two firmware partitions. `sysupgrade` writes the
  inactive one, and `fw_setenv boot_part <1|2>` followed by `reboot` switches
  back to the other one.
- **SXR80 and SXS80** have no second firmware partition in OpenWrt, so a failed
  `sysupgrade` cannot be rolled back by switching partitions.
- For recovery (serial console, TFTP) see the OpenWrt device pages:
  [MX5300](https://openwrt.org/toh/linksys/mx5300),
  [MX4200 v1 and v2](https://openwrt.org/toh/linksys/mx4200_v1_and_v2),
  [SXR80](https://openwrt.org/toh/netgear/sxr80),
  [SXS80](https://openwrt.org/toh/netgear/sxs80).
- When coming from a build without NSS, start with default settings
  (`sysupgrade -n`) and keep software and hardware flow offloading and packet
  steering off.
- Coming from r2 to r5, settings can be kept (`sysupgrade` without `-n`).
  Packages installed after flashing are not kept; install them again.
- **r6 has no MAP-E or MAP-T:** `kmod-nat46` and `map` are no longer in the
  images. The NSS patches for nat46 do not apply to the nat46 of OpenWrt
  25.12.7. To use MAP-E, build the images yourself with these two packages
  enabled; see [Configs](custom/README.md#5-configs). DS-Lite, 6rd and PPPoE
  are not affected.
- **Coming from r4 or earlier: since r5 all devices have the same packages, so
  some packages of r4 are gone:**
  `adblock` and `tailscale` (MX5300, SXR80), `dawn` and `umdns` (MX4200v1) and
  the Spanish LuCI translations. Install them with `apk` if you need them. Their
  settings in `/etc/config` are kept. `usteer` and `hostapd-utils` are now
  included on all devices, and `accel_delay_pkts` is now 24 on the MX4200v1 too.
  See [Configs](custom/README.md#5-configs).

## What r6 has been tested with

r6 is r5 rebased onto OpenWrt 25.12.7 (kernel 6.12.122, mac80211 backports
6.18.67). The fixes are the same as in r5. Thirteen NSS patches for mac80211 and
ath11k and one for the kernel had to be adapted by hand to the new upstream
code, among them the NSS mesh offload patch; see
[Changes from qosmio `25.12-nss`](custom/README.md#changes-from-qosmio-2512-nss).
On each device the update from r5 (on the MX5300: from r4), both NSS cores,
`accel_delay_pkts` and the kernel log were checked.

| Device | Also tested with r6 | Not tested with r6 |
|---|---|---|
| MX4200v1 (two devices) | Mesh nodes of a home network (3-node 802.11s mesh, `mesh_fwding 0`) since 2026-12-22; one of them also as access point. Throughput over the mesh, see [Testing](custom/README.md#r6) | Use as a router |
| SXR80 (one device) | Mesh node and access point of the same home network since 2026-12-22. Throughput over the mesh | Use as a router |
| MX5300 (one device) | Access point on the 2.4 GHz ath11k radio with one Wi-Fi client (WPA2, TCP and UDP, NSS acceleration of the bridged traffic) | Mesh, 5 GHz radios, use as a router; mesh last tested with r4, router use with r2 |
| SXS80 (one device) | Joined the mesh of the home network as a fourth node for 30 minutes (`mesh_fwding 0`; ping and TCP/UDP through the mesh) | Wi-Fi clients, use as a router, first installation from the stock firmware |

Details and the results of earlier versions:
[Testing](custom/README.md#testing). Known problems:
[Known issues](custom/README.md#known-issues).

## Reporting problems

Open an [issue](https://github.com/nanotech17/openwrt-qualcommax-nss/issues) in
this repository. Please do not report problems with these images to qosmio or
to the OpenWrt project, because they are not responsible for this build. This
is a personal project, so answers may take time.

The fixes of this build are kept in this repository. They have not been sent
upstream, and there is no plan to do so. The problem that fix 9 solves is also
reported in [qosmio/openwrt-ipq#94](https://github.com/qosmio/openwrt-ipq/pull/94).

## License

Same as OpenWrt and the respective packages (mostly GPL-2.0). The patches in
this branch are under the license of the files they modify.
