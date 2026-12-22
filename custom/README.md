# OpenWrt 25.12.7 with NSS for Linksys MX5300, MX4200v1 and Netgear SXR80, SXS80

**This is a personal custom build based on OpenWrt 25.12.7.** It is not an
official OpenWrt release and is not supported by the OpenWrt project or by the
authors of the NSS patches it uses. It contains bug fixes and setting changes
that improve the performance and stability of mesh access points and Internet
routers with NSS offload enabled, plus a small number of packages that I need in
my environment. It is made for my own MX5300, MX4200v1, SXR80 and SXS80 and
published in case it is useful to others.

This branch builds OpenWrt 25.12.7 with Qualcomm NSS offload (Ethernet, ECM and
Wi-Fi including 802.11s mesh) for four devices: the Linksys MX5300, the
Linksys MX4200v1, the Netgear SXR80 and the Netgear SXS80.

- Base: OpenWrt tag `v25.12.7` (kernel 6.12.122, mac80211 backports 6.18.67).
- NSS: the commits of [qosmio/openwrt-ipq](https://github.com/qosmio/openwrt-ipq)
  `25.12-nss` (`d6848fa2ea`), rebased onto `v25.12.7`. That branch was based on
  an earlier 25.12 snapshot (kernel 6.12.91, backports 6.18.26). Up to r5 this
  build was based on `v25.12.6` (kernel 6.12.112, backports 6.18.55), on the
  branch `custom/v25.12.6-nss`.
- NSS firmware 11.4 (needed for NSS mesh), from qosmio/nss-packages
  `NSS-12.5-K6.x`.
- Feeds: the commits pinned by `v25.12.7`, plus the NSS feeds, all pinned in
  `custom/feeds.conf`.
- Images: see the [Releases page](https://github.com/nanotech17/openwrt-qualcommax-nss/releases). The latest is r6. Which file to use,
  what r6 has been tested with and how to report problems are in the
  [top-level README](../README.md). The changes of each version are listed in
  [Version history](#version-history).

## Terms and setup

- **NSS** (Network Subsystem): the network processor in Qualcomm IPQ807x SoCs.
  It forwards packets and Wi-Fi frames instead of the CPU ("offload").
- **ECM** (Enhanced Connection Manager, `qca-nss-ecm`): the kernel module that
  decides which connections NSS accelerates.
- **DS-Lite, MAP-E**: ways to carry IPv4 over an IPv6-only access network, used
  by many ISPs in Japan. DS-Lite uses the `tunipip6` tunnel of NSS. MAP-E is not
  in the images since r6 (see [Configs](#5-configs)).
- **`mesh_fwding 0`** (`dot11MeshForwarding` off): 802.11s mesh nodes do not
  forward frames for each other, so every node must be in range of every other
  node and be its direct peer. The home network where this build runs uses
  this setting (three nodes, all in range of each other). Fix 8 works only in
  this setting. Fix 9 was found and tested in this setting; it was not tested
  with forwarding on. The other fixes do not depend on it.
- **mpp, HWMP**: in 802.11s, an mpp (mesh proxy path) entry tells which mesh
  node a station behind it (a host on its LAN) can be reached through. HWMP is
  the path discovery protocol of 802.11s.

## Contents

| Path | What |
|---|---|
| commits on this branch | rebase of the NSS patches, ported fixes, fixes of this build (below) |
| `custom/build.sh` | prepares the tree for one device and builds it |
| `custom/feeds.conf` | pinned feeds |
| `custom/configs/common.config` | one config for all devices |
| `custom/patches/nss_packages/` | patches for the nss_packages feed (`feed/` is applied to the whole feed, the others to one package) |
| `custom/files/common/` | files added to the image of all devices |

## Changes from qosmio `25.12-nss`

| Commit | Change |
|---|---|
| `qualcommax: NSS: rebase patches for 6.12.112` | Three patches taken from AgustinLorenzo/openwrt `0c375ad6fc` (6.12.95 rebase); the bonding LAG patch adapted to 6.12.112 |
| `ath11k_nss: rebase patches for backports 6.18.55` | Five patches adapted by hand (see the commit message), the rest refreshed |
| `qualcommax: NSS: rebase patches for 6.12.122` (r6) | `0600-1` (ECM core): `__gre_xmit()` got a `flags` argument upstream; the patch sets `skb_iif` before the new call. The other kernel patches refreshed |
| `mac80211, ath11k_nss: rebase patches for backports 6.18.67` (r6) | Adapted by hand to upstream changes: `199-001`, `236-001`, `245`, `335-0005`, `657` (802.3 tx path in `tx.c`, which upstream split into an inner and an outer function), `300` (NSS mesh offload; upstream now checks `mpath_expired()` under the lock in `mpath_lookup()`), `336`, `829`, ath11k `199-003`, `314`, `373`, and `999-800` (a hunk that applied with fuzz in the wrong function). `342` removed: upstream and the adapted `199-001` and `245` already contain its checks. The rest refreshed. Details in the commit message |
| `custom: qca-nss-clients: GRE: use netns_immutable on 6.12.114 and later` (r6) | `net_device::netns_local` was renamed upstream (`custom/patches/nss_packages/qca-nss-clients/`) |
| `ath11k_nss: fix AP_VLAN ext_vdev cleanup and open error path`, `ath11k_nss: drop memcpy workaround for mcast_rate` | Ported from qosmio/openwrt-ipq `main-nss` (not in `25.12-nss`) |
| `qualcommax: switch to wpad-openssl, libustream-openssl and apk-openssl` | Ported from AgustinLorenzo/openwrt `a9fd5032a7` |

## Fixes and settings of this build

Fixes and settings share one numbering, which the release notes also use.

| # | Type | Change | Where | Devices |
|---|---|---|---|---|
| 1 | fix | ath11k NSS mesh: drop "mpath not found" exception packets | commit on this branch (`package/kernel/mac80211/patches/nss/ath11k/999-990-...`) | all |
| 2 | fix | Disable tx checksum offload on ath10k mesh interfaces too | commit on this branch (`package/kernel/mac80211/files/disable_mesh_chksum_ath11k.hotplug`) | all (only matters with ath10k radios, i.e. the MX5300's QCA9984) |
| 3 | fix | qca-nss-clients tunipip6: release the route in the encap exception path | `custom/patches/nss_packages/` (applied to the nss_packages feed) | all |
| 4 | setting | Set ECM `accel_delay_pkts` to 24 at boot | `custom/files/common/` | all (MX4200v1 since r5) |
| 5 | setting | One config and package selection for all devices | `custom/configs/common.config` | all (since r5) |
| 6 | fix | ath11k NSS: revert `999-233` "Disable rx_header tlv for 2K SKB" (mesh broadcast loss) | `package/kernel/mac80211/patches/nss/ath11k/999-904-Revert-233-ath11k-Disable-rx_header-tlv-for-2K-SKB.patch` (since r2) | all |
| 7 | fix | ath11k NSS: fix the context pointer of the wifili ext and event callbacks | `999-905-...`, `999-995-...` in the same directory (since r2) | all |
| 8 | fix | mac80211 mesh: send unicast for an unknown station to all peers (first-frame loss to idle stations) | `package/kernel/mac80211/patches/nss/subsys/999-930-...` | all |
| 9 | fix | ath11k NSS mesh: invalidate the cache before reading mesh link special data ("unknown packet type received in mesh link vdev") | `package/kernel/mac80211/patches/nss/ath11k/999-996-...` (since r4) | all |
| 10 | setting | No MAP-E/MAP-T in the images; nat46 is OpenWrt's without the QCA patches | `custom/configs/common.config`, `package/kernel/nat46/patches/`, `custom/patches/nss_packages/feed/` (since r6) | all |

### 1. ath11k NSS mesh "mpath not found" exceptions

With 802.11s mesh offloaded to NSS, NSS returns a packet to the host when it has
no mesh path for the destination. The driver re-sent the packet after
`eth_type_trans()` had removed the Ethernet header. mac80211 then read the start
of the IP header as the destination MAC address and created bogus mesh paths
(`60:xx:...` for IPv6). These paths fill the NSS mesh path table. Once the table
is full, adding real paths fails too, and the log fills with
`failed to add an entry to mpath table`.

The fix drops these packets. They were never delivered before either. Path
discovery does not depend on them, because NSS reports a separate
`PATH_NOT_FOUND` event for that.

An alternative fix was tested first: keep the Ethernet header and re-send the
packet. Under load it made an MX5300 reset without any kernel message, so it is
not used.

Without this fix, restarting `wpad` (`/etc/init.d/wpad restart`) clears both
tables for a while, and so does a reboot.

### 2. ath10k mesh checksum offload

The NSS patches already turn off `tx-checksumming` on ath11k mesh interfaces.
ath10k mesh interfaces need the same workaround. With checksum offload on, TCP
over the mesh link fails or crawls while ping works.

### 3. tunipip6 (DS-Lite) dst leak

`nss_tunipip6_encap_exception()` did not release the route it looked up when it
passed a packet up to the stack. Every such packet leaked a dst entry, and
`ip_dst_cache` (SUnreclaim) grew without bound. The leak was large with
`accel_delay_pkts=24` on DS-Lite. The fix adds the missing `ip_rt_put()`.

### 4. `accel_delay_pkts=24`

The `qca-nss-ecm` init script writes `1` to
`/sys/kernel/debug/ecm/ecm_classifier_default/accel_delay_pkts` every time it
loads ECM. With `1`, ECM does not accelerate the DS-Lite tunnel or one-way UDP,
so that traffic stays on the CPU.

With `24`, ECM handles the first 24 packets of each connection on the CPU and
then accelerates the connection, even if traffic flows in one direction only.
`/etc/init.d/ecm-accel-delay` (START=27, after ECM) writes the value at boot. A
uci-defaults script enables it on the first boot, so the value is 24 after a
`sysupgrade` with or without kept settings. Up to r4 the MX4200v1 images kept
the default `1`.

Notes:

- Any value other than `1` applies the DSCP and mark seen in one direction to
  both directions. This can affect QoS classification and mwan3 or policy
  routing marks.
- On MAP-E, values other than `1` were seen to stall upstream UDP when a
  translated port was reused. Check this before using such a value on MAP-E.
- Restarting ECM (`/etc/init.d/qca-nss-ecm restart`) writes `1` again. Run
  `/etc/init.d/ecm-accel-delay start` afterwards.

### 5. Configs

All devices are built from `common.config`. `custom/build.sh` adds one line that
selects the device profile, and the profile selects the drivers and the board
file that the device needs. Other packages and settings are the same on all
devices. `ALL_KMODS` is not set.

- Router: DS-Lite, 6rd, PPPoE, WireGuard, `ddns-scripts`, `miniupnpd`.
  MAP-E and MAP-T (`map`, `kmod-nat46`) are not included since r6 (fix 10).
- Wi-Fi: `usteer` with `luci-app-usteer`, `hostapd-utils`, `wifischedule`.
- Monitoring: `collectd` with `luci-app-statistics`, `lm-sensors`,
  `tcpdump-mini`, `conntrack`, `iperf3`, `htop`.
- LuCI in English only.
- Not included: `adblock`, `tailscale`, `dawn`, `umdns` (parts of earlier
  versions; `umdns` was only there for `dawn`).

The ath11k and NSS memory profile is 512M on all devices, also on those with
more memory.

Up to r4 each device had its own config.

**MAP-E, MAP-T (fix 10).** Up to r5 the images had `kmod-nat46` with the QCA
patches that qosmio carries (`101` to `122`) and `map`. OpenWrt 25.12.7 updated
nat46 to a much newer version (2026-12-14, with security fixes), and 7 of these
19 patches no longer apply. r6 removes the QCA patches and keeps OpenWrt's
nat46. `kmod-nat46` and `map` are off by default. To use MAP-E, set
`CONFIG_PACKAGE_kmod-nat46=y` and `CONFIG_PACKAGE_map=y` in
`custom/configs/common.config` before building; both build, and so does ECM.
NSS does not accelerate MAP-T in this build: ECM enables its MAP-T support only
when `kmod-qca-nss-drv-map-t` is selected, which needs the QCA nat46 patches
(`custom/patches/nss_packages/feed/0001-...`). MAP-E and MAP-T were not tested
on a real line, neither in r5 nor in r6.

The config sets `CONFIG_KERNEL_BUILD_USER="builder"` and
`CONFIG_KERNEL_BUILD_DOMAIN="buildhost"`, and leaves the `nss_packages` and
`sqm_scripts_nss` feeds out of `distfeeds.conf`.

### 6. Mesh broadcast loss (revert of `999-233`)

Symptom (r1): on a mesh node, broadcast and multicast frames from the mesh
stop reaching the host, while the mesh peer stays `ESTAB` and unicast keeps
working for a while. ARP, DHCP, IPv6 neighbor discovery and mDNS from the mesh
side fail, so the node and the clients behind it lose the network. NSS keeps
the frames instead of handing them to the host (`n2h_n2h_tot_payloads` in the
NSS stats grows by about 10 per second and `drv_rx_buffers_ext_pkt` stops).
After about 25 minutes the NSS buffer pool is used up and the WLAN firmware
stops answering WMI commands (`failed to request fw stats: -110`,
`ce desc not available for wmi command`). Only a reboot recovers.

Trigger: a UDP broadcast that is split into two IP fragments, where the second
fragment is about 1372-1388 bytes long (UDP payload of about 2761-2887 bytes at
MTU 1500; the exact limits were not measured). One such frame from the mesh is
enough. In practice the sender was `usteer` (UDP port 16720), whose remote
updates grow with the number of nodes and clients and are sent as a single
datagram.

Cause: the NSS patch `999-233-ath11k-Disable-rx_header-tlv-for-2K-SKB`, which
is active with `CONFIG_ATH11K_MEM_PROFILE_512M=y` (all devices). With NSS it
makes the RX buffers smaller (1816 bytes) and stops requesting the
`rx_pkt_header` TLV. With it reverted, the trigger did not cause the problem.
The AgustinLorenzo/openwrt builds also revert `999-233`, and the problem was
not seen with them.

The fix reverts `999-233` (`999-904-Revert-233-ath11k-Disable-rx_header-tlv-for-2K-SKB.patch`;
not to be confused with `999-904-ath11k-nss-use-wrapper-to-avoid-cast.patch`
from the NSS patches). The cost is the memory
the patch saved for the RX buffers; no lack of memory was seen in the tests.

A change to `usteer` that splits its updates into datagrams of up to 1200
bytes ([openwrt/usteer#25](https://github.com/openwrt/usteer/pull/25), not
merged as of this writing) would also avoid this trigger on the sending side,
but not the cause.

### 7. wifili callback context

Two pointer mix-ups in the ath11k NSS code, found while debugging fix 6. They
were not the cause of the broadcast loss.

- `999-905`: the wifili ext callback received the `ath11k_base` pointer offset
  by `netdev_priv()`. A MIC error exception would have taken a lock and walked
  the radios at that wrong address. The patch uses the pointer as is. It also
  adds a rate-limited debug message (NSS debug mask only) for `INVALID_PEER`
  exceptions.
- `999-995`: NSS calls the wifili event callback with the pointer registered
  for the interface the message came from: `ath11k_base` for the SoC, but
  `ath11k` for each radio. Events from a radio were handled as if the pointer
  were an `ath11k_base`, about once a second (peer stats, under
  `ab->base_lock`). With the NSS debug messages on, this caused an oops on the
  MX4200v1. The patch maps the pointer back to its `ath11k_base` and drops
  events from unknown pointers.

### 8. First frames to an idle station behind another node

Symptom: with `mesh_fwding 0`, a host that starts talking to a host behind
another mesh node after about 10 minutes of silence gets no answer for several
seconds; after that, traffic is normal. A Linux host with a stale ARP entry
waits about 8.5 seconds (5 s DELAY and 3 unicast probes, then a broadcast ARP
request). Mesh nodes themselves are affected the same way, for example SSH from
one node to the LAN address of another.

Cause: mac80211 forgets a proxied station (mpp entry) 600 seconds after it was
last used. A unicast frame for a station with no mpp entry is addressed to the
station's own MAC address as the mesh destination, and HWMP path discovery is
started for it. No mesh node answers a PREQ on behalf of a station behind it,
so the PREQs time out after about 3 seconds and, with no mesh gate, the queued
frames are dropped (`dropped_frames_no_route` grows). Only a broadcast (the ARP
request) gets through and teaches the nodes the mpp entry again. Upstream
mac80211 behaves the same; the NSS patches do not change this.

The fix (`999-930`) applies only when `dot11MeshForwarding` is off, where
every mesh node is a peer. If the destination is neither a peer nor has an mpp
entry, `mesh_nexthop_resolve()` sends a copy of the frame to every established
peer instead of starting path discovery, addressed to that peer with the real
destination in the 6-address extension, the same way frames are handed to
mesh gates. The node that has the station bridges the frame to it, and the
reply creates the mpp entry, so later frames go to one peer only. If no copy
can be made, path discovery runs as before. The cost is that frames for an
unknown station are copied to all peers and flooded on their LANs until the
station answers, like unknown unicast on a bridge.

The first version of this patch prepared the queue for the copies with
`__skb_queue_head_init()`, which leaves the queue lock uninitialized, and
`ieee80211_add_pending_skbs()` takes that lock. Both test nodes reset the
first time the path was used (oops in `queued_spin_lock_slowpath` under
`mesh_path_send_to_peers`, captured with ramoops). The committed version uses
`skb_queue_head_init()`.

Tests (development build before r3; two MX5300, plus a Linksys E8450 with OpenWrt 25.12.5 as a third,
unpatched peer; mesh on ch 36, HE80, SAE, `mesh_fwding 0`):

| Test | Without the patch | With the patch |
|---|---|---|
| Ping to a host behind another node after 11 minutes of silence | first reply after about 9 s, 9 of 15 lost, `dropped_frames_no_route` +12 | first reply to the first ping, none lost |
| SSH from one node to another node's LAN address after 11 minutes | stalled about 12 s | about 0.9 s |
| Unicast to a MAC no node knows, 5 minutes (about 27,800 frames through the new path, 1 and 2 peers) | - | no reset, no kernel warnings, each copy delivered once |
| Same idle test with 2 peers (copy path) | - | first reply to the first ping, no duplicates |

On the home network (two MX4200v1 and one SXR80), a ping from a host behind
one MX4200v1 to an idle host behind the other, after 11 minutes of silence,
got its first reply to the first ping (before: after about 8.5 s, 41 pings
lost).

### 9. "unknown packet type received in mesh link vdev"

Symptom: with `mesh_fwding 0`, a mesh node logs
`unknown packet type received in mesh link vdev <N>` now and then (about 5-20
times a day per node on the home network, more under broadcast load), where
`<N>` is a value that is not a packet type (for example 8, 4 or 1057137716).
Each message is a multicast or broadcast frame from the mesh that the host
drops. NSS still bridges most of these frames to the LAN, so the loss was
small, but the host never sees them.

Cause: NSS writes the packet type into the metadata in the skb headroom and
hands the buffer to `ath11k_nss_mesh_link_vdev_special_data_receive()`. The
other special data callbacks (`ath11k_nss_vdev_special_data_receive()` and
`ath11k_nss_mesh_obj_ext_data_callback()`) unmap the buffer first, which drops
the CPU cache lines; this one did not. When a line from the previous use of the
buffer was still in the cache, the CPU read that old value instead of the one
NSS wrote, and the frame was dropped as an unknown type. The MCBC_RX path then
also reads the `hal_rx_desc` at `skb->head`, which can be stale the same way.

The fix (`999-996`) unmaps the descriptor area (at least `hal_desc_sz`) before
reading it.

Tests (MX4200v1 on the home network, 3-node mesh, `mesh_fwding 0`, UDP
broadcast from a host on the LAN of another node):

| Test | Result |
|---|---|
| Without the fix, 250 broadcast frames per second | 66-168 messages per hour |
| Debug build that read the type before and after the unmap, 1 hour at 250 frames per second | no message; 240 of 240 changed values read 14 (MCBC_RX) after the unmap |
| Fix as committed, 250 frames per second (183,412 frames) | no message, no kernel warnings, no ping loss |
| Fix as committed, about 5 hours of normal use on the home network | no message (about 4.5 expected without the fix) |
| r4 image, 11.6 hours on the home network, including broadcast and traffic tests | no message, no kernel warnings (about 7.6 expected without the fix) |

At 250 frames per second the broadcast took about 23% of the airtime at the
6 Mbit/s basic rate. Higher rates were not used on the home network.

## Testing

Each table names the version it was tested with. What r6 has been tested with is
summarized in the [top-level README](../README.md#what-r6-has-been-tested-with).
The tests of fixes 8 and 9 are in their sections above.

### r1

r1 was tested on one MX5300 and one MX4200v1, with a Linksys E8450 (OpenWrt 25.12.5) as
the mesh peer and Linux hosts on the LAN and WAN sides (1 GbE).

| Test | MX5300 | MX4200v1 |
|---|---|---|
| DS-Lite (B4), TCP 1/4 streams, both directions | 915 Mbit/s, CPU about 1% (NSS) | 915 Mbit/s with `accel_delay_pkts=24` (see known issues) |
| DS-Lite, UDP 900 Mbit/s | no or 0.05% loss | same, with `accel_delay_pkts=24` |
| 802.11s mesh over ath11k (5 GHz, ch 36, HE80), NSS offloaded | 565-650 Mbit/s, CPU 1-2% | 516-634 Mbit/s, CPU 1% |
| 802.11s mesh over ath10k (QCA9984, ch 120, VHT80) | 609-643 Mbit/s | (no ath10k radio) |
| Mesh path deleted 20 times under load (fix 1) | no bogus paths, NSS path table not full | same |
| 10 minutes under load, mesh path deleted every 20 s | no reset, no kernel warnings | same |

The mesh throughput is limited by the E8450 as the iperf3 endpoint. The results
were the same as with the previous build of these devices
(AgustinLorenzo/openwrt based, kernel 6.12.94) in the same setup.

### r2 (fixes 6 and 7)

Broadcast loss (fix 6). A Linux host sent a UDP broadcast with 2840 bytes of
payload (second fragment 1388 bytes) once a second over the LAN of an MX5300
gateway, which forwarded it over the mesh (ath11k, 5 GHz ch 60, HE80) to the
node under test.

| Image on the node under test | Result |
|---|---|
| r1 on an MX4200v1 | broadcast loss 3 of 3 times, within 1 minute after the mesh peer came up |
| r1 with debug changes (`999-233` present) on an MX4200v1 | 3 of 3 times, same |
| r1 with debug changes, `999-233` reverted, on an MX4200v1 | no loss in 60 minutes (about 900 triggers in the first 15 minutes) |
| r2 on an MX4200v1 | no loss, 2 × 60 minutes (sysupgrade and reboot, about 3600 triggers each) |
| r2 on an MX5300 (mesh node) | no loss, 10 minutes (595 triggers) |

Before the trigger was known, the loss happened on its own several times a day
with r1 and with the debug builds that contain `999-233`. Each time it was
checked (4 times), such a frame from `usteer` had arrived just before. With
`999-233` reverted, 4 of 4 one-hour runs without the injected trigger had no
loss.

The r1 tests were repeated on the MX5300 with r2 (USB 3 NIC on the LAN
side; same setup otherwise):

| Test | MX5300 r2 |
|---|---|
| DS-Lite (B4), TCP 1/4 streams | up 890 Mbit/s, down 915 Mbit/s, CPU about 0% |
| DS-Lite, UDP 900 Mbit/s | down 899 Mbit/s (0.08% loss); up 745 Mbit/s without loss |
| 802.11s mesh over ath11k (ch 36, HE80) | up 888-893 Mbit/s, down 597-713 Mbit/s, CPU 0-1% |
| 802.11s mesh over ath10k (ch 120, VHT80) | up 694 Mbit/s, down 527 Mbit/s |
| Mesh path deleted under load (fix 1) | no bogus paths, NSS path table not full |
| Mesh path deleted every 20 s under load, 5 minutes | no reset, no bogus paths, free memory stable |
| Recovery after deleting the mesh path once | about 58 s |

The UDP upload stays below 900 Mbit/s with the sending host used here. The r2
MX5300 also ran as the gateway of a home network (DS-Lite, `adblock`,
`tailscale`, mesh to an MX4200v1) from 2026-10-25 to 2026-10-30, when it was
replaced by another router.

### SXR80

The SXR80 has run as a mesh node of the home network (with two MX4200v1,
`mesh_fwding 0`) since r3 (2026-11-10), with r4 since 2026-11-29, with r5
since 2026-12-16 and with r6 since 2026-12-22. It has no ath10k radio. The
r6 mesh throughput is below; the other throughput tests above were not repeated
on it.

### r6

Home network: one SXR80 (wired to the gateway) and two MX4200v1, 802.11s mesh on
5 GHz ch 100, HE80, SAE, `mesh_fwding 0`. The three nodes were updated from r5
one by one on 2026-12-22 and checked after each update (mesh peers, ping and
iperf3 through the mesh, 30 minutes of logs). An SXS80 with r6 joined the same
mesh for 30 minutes as a fourth node.

iperf3 between the mesh nodes themselves (TCP, 4 streams, 10 s). The nodes are
the iperf3 endpoints here, so the sending node does the TCP work on its CPU:

| Path | Signal | Throughput |
|---|---|---|
| MX4200v1 A to SXR80 / back | -52 dBm | 1.35 / 1.05 Gbit/s |
| MX4200v1 A to MX4200v1 B / back | -73 dBm | 588 / 578 Mbit/s |
| SXR80 to MX4200v1 B / back | -71 dBm | 710 / 601 Mbit/s |

CPU use, per core, during these tests: on the sending node one core was busy
with softirq (28-45% at about 600 Mbit/s, 84-89% at 1.3 Gbit/s); on the
receiving node, where NSS decapsulates the mesh frames, the busiest core was at
19-51%. With a host behind a node as the sender (wired LAN to mesh, forwarded
by ECM and NSS, 591 Mbit/s from a host behind MX4200v1 A to MX4200v1 B), the
busiest core of the forwarding node was at 2%.

MX5300, access point on the 2.4 GHz ath11k radio (ch 11, HE20, WPA2), one
Linux client (MediaTek MT7925), wired LAN host on the other side:

| Test | Result |
|---|---|
| Association, 4 times | all succeeded |
| TCP both directions, UDP LAN to Wi-Fi, 20 Mbit/s for 20 s each | 20 Mbit/s each, UDP 0 of 34,530 lost; ECM accelerated the TCP and UDP connections |
| Ping across 3 group rekeys (every 60 s) | no loss |
| Ping LAN to Wi-Fi while the client is in power save | 21 of 30 answered (30 of 30 with power save off). r5 showed the same (20 of 30), so this is not new in r6; the cause was not found |

## Known issues

- **Dynamic MU-EDCA.** The NSS patch `203-mac80211-ath11k-fw-dynamic-muedca`
  adds `NL80211_CMD_UPDATE_HE_MUEDCA_PARAMS` and `NL80211_ATTR_HE_MUEDCA_PARAMS`
  at the end of the kernel's nl80211 enums, and the hostapd patch `900` adds
  them at the end of hostapd's copy of `nl80211.h`. The two copies have
  different numbers of entries, so the numbers do not match and hostapd does
  not see the firmware's MU-EDCA updates. The beacons keep the configured
  MU-EDCA values, as in OpenWrt without NSS. This is the same in qosmio
  `25.12-nss`.
- **DS-Lite on the MX4200v1 up to r4.** These images keep the default
  `accel_delay_pkts=1`, so the DS-Lite tunnel runs on the CPU (about 760 Mbit/s
  upload, UDP loss). r5 sets `24` (fix 4). DS-Lite was not tested again on the
  MX4200v1 with r5 or r6.
- **ath10k is not offloaded (MX5300).** Traffic of the QCA9984 radio of the
  MX5300 is handled by the CPU: the ath10k driver has no NSS support, and the
  mac80211 NSS redirect that could put it on NSS is not enabled in this build.
  With an access point on that radio, ECM accelerated no connection and the
  softirq time was up to 10 times that of the same test on the ath11k radio
  (r5, 2026-12-22).
- **Clock warning at boot on the MX5300, SXR80 and SXS80.** `gcc_usb0_master_clk` and
  `gcc_usb1_master_clk status stuck at 'on'` with a `WARNING` from
  `clk-branch.c:87` on the MX5300. The previous build of the MX5300 shows the
  same. The SXR80 and SXS80 show it too; on the SXS80 it also
  appears with official OpenWrt 25.12.6. No effect was seen.
- **Mesh path recovery.** After a mesh path is deleted by hand under load, it
  took about 35 seconds to come back in this test setup (about 58 seconds in
  the r2 test). The previous build behaved the same in the same setup.

## Building

On a host that can build OpenWrt (see the OpenWrt build system documentation):

```sh
git clone -b custom/v25.12.7-nss https://github.com/nanotech17/openwrt-qualcommax-nss.git openwrt
cd openwrt
custom/build.sh mx5300 -j$(nproc)      # or: mx4200v1, sxr80, sxs80
```

`custom/build.sh` does the following:

1. Writes `feeds.conf` from `custom/feeds.conf`.
2. Updates and installs the feeds.
3. Copies the nss-packages patch into the feed.
4. Puts `custom/files/common` in place as `files/`.
5. Writes `.config` from `custom/configs/common.config` and the profile of the
   device.
6. Runs `make defconfig` and stops if it drops or changes a line of that config.
7. Runs `make download` and `make`.

When switching devices in the same tree, just run it again with the other
device. The images are in `bin/targets/qualcommax/ipq807x/`.

## Installing

See [Which file to use](../README.md#which-file-to-use) and
[Before installing](../README.md#before-installing) in the top-level README.
The ECM init script turns packet steering off.

## Version history

| Version | Changes |
|---|---|
| r1 | First release. **Do not use on a device that uses 802.11s mesh:** after a mesh node receives a certain fragmented broadcast, NSS stops passing broadcast and multicast frames from the mesh to the host, and the node later becomes unreachable (fixed by fix 6). |
| r2 | Fixes 6 and 7. |
| r3 | Fix 8. Adds an SXR80 image, built with the MX5300 config. |
| r4 | Fix 9. The SXR80 gets its own config and files (same image contents as in r3). |
| r5 | One config for all devices: same packages, `accel_delay_pkts=24` also on the MX4200v1. `usteer` and `hostapd-utils` on all devices; `adblock`, `tailscale`, `dawn`, `umdns` and the Spanish LuCI translations removed. Adds SXS80 images. No change to the fixes. |
| r6 | Rebased onto OpenWrt 25.12.7 (kernel 6.12.122, backports 6.18.67); NSS patches adapted. Fix 10: MAP-E/MAP-T (`kmod-nat46`, `map`) removed from the images. No change to fixes 1-9. |

Details are in the release notes of each version.

## License

Same as OpenWrt and the respective packages (mostly GPL-2.0). The patches in this
branch are under the license of the files they modify.
