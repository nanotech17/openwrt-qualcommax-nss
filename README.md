# OpenWrt 25.12.6 with NSS for Linksys MX5300, MX4200v1 and Netgear SXR80

**A personal custom build, not an official OpenWrt release.** It is not
supported by the OpenWrt project or by the authors of the NSS patches it uses
(qosmio and others). It is made for my own devices and published in case it is
useful to others.

- **Latest images: r4**
  ([custom-v25.12.6-nss-r4](https://github.com/nanotech17/openwrt-qualcommax-nss/releases/tag/custom-v25.12.6-nss-r4)).
  All versions are on the
  [Releases page](https://github.com/nanotech17/openwrt-qualcommax-nss/releases).
  Do not use r1 on a device that uses 802.11s mesh.
- What this build changes, the test results and how to build it:
  [`custom/README.md`](custom/README.md).
- Based on the `25.12-nss` branch of
  [qosmio/openwrt-ipq](https://github.com/qosmio/openwrt-ipq), rebased onto
  OpenWrt `v25.12.6`. The README of qosmio/openwrt-ipq is kept as
  [`README.qosmio.md`](README.qosmio.md) for its background on NSS. Its
  Quickstart, branch list and contact details are qosmio's and do not apply to
  this build.

## Which file to use

| Device | From the stock firmware (first installation) | From OpenWrt (`sysupgrade`) |
|---|---|---|
| Linksys MX5300 | `...-linksys_mx5300-squashfs-factory.bin` (firmware update page of the Linksys web UI) | `...-linksys_mx5300-squashfs-sysupgrade.bin` |
| Linksys MX4200 **v1** | `...-linksys_mx4200v1-squashfs-factory.bin` (firmware update page of the Linksys web UI) | `...-linksys_mx4200v1-squashfs-sysupgrade.bin` |
| Netgear SXR80 | `...-netgear_sxr80-squashfs-factory.ubi`, as described on the OpenWrt device page | `...-netgear_sxr80-squashfs-sysupgrade.bin` |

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
- **SXR80** has no second firmware partition in OpenWrt, so a failed
  `sysupgrade` cannot be rolled back by switching partitions.
- For recovery (serial console, TFTP) see the OpenWrt device pages:
  [MX5300](https://openwrt.org/toh/linksys/mx5300),
  [MX4200 v1 and v2](https://openwrt.org/toh/linksys/mx4200_v1_and_v2),
  [SXR80](https://openwrt.org/toh/netgear/sxr80).
- When coming from a build without NSS, start with default settings
  (`sysupgrade -n`) and keep software and hardware flow offloading and packet
  steering off.
- Coming from r2 or r3, settings can be kept (`sysupgrade` without `-n`).
  Packages installed after flashing are not kept; install them again.

## What r4 has been tested with

Each image was tested on one device of each model only.

| Device | Tested with r4 | Not tested with r4 |
|---|---|---|
| MX4200v1 | Mesh node of a home network (3-node 802.11s mesh, `mesh_fwding 0`) since 2026-11-29, including the broadcast tests of fix 9 | Use as a router (DS-Lite, PPPoE, ...) |
| SXR80 | Mesh node of the same home network since 2026-11-29 | Throughput tests, use as a router |
| MX5300 | Two-node test mesh (ch 36, `mesh_fwding 0`) on 2026-11-29 and 11-30 | Use as a router (DS-Lite, PPPoE, ...); last tested with r2 |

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
