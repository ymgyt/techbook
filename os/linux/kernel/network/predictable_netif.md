# Predictable Network Interface Names

`enp0s31f6`

`en`  : ethernet
`p0`  : PCI Bus
`s31` : PCI Device (Slot)
`f6`  : PCI Function

PCI address `0000:00:1f.6` (31は0x1f)


## 流れ

* NIC Driver `register_netdev()` で`eth0`を割り当て
* uevent でsystemd-udevdがsysfsからPCI情報を取得
* `enp0s31f6`を生成して、rtnetlinkでrename
* `net_device` をrename

```sh
❯ journalctl -k -b | lines | find "renamed from"
host kernel: e1000e 0000:00:1f.6 enp0s31f6: renamed from eth0
host kernel: iwlwifi 0000:2b:00.0 wlp43s0f0: renamed from wlan0
```
