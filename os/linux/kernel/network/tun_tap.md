# TUN/TAP

* TUN: network tunnel L3(IP) をuserspaceで制御
* TAP: network tap    L2(Ethernet frame) をuserspaceで制御

## TUN

* Kernelからみると`struct net_derive`にみえる
  * いわゆる仮想NIC
* Userspaceからみると`/dev/net/tun` というchar deviceにみえる

Userspaceは

```sh
fd = open("/dev/net/tun", O_RDWR);
ioctl(fd, ....);
```

別applicationが`curl http://10.0.0.2` のようにnetwork callをすると
syscall -> TCP/IP stack -> Routing decision -> tun drivder -> fdにcopy

### Example

1. userspace open

```sh
fd = open("/dev/net/tun", O_RDWR);
```

tun driver は`struct tun_file` を作り、`struct file->private_data` にいれる


2. `TUNSETIFF`

fdに対して、`ioctl()` で `TUNSETIFF` を呼ぶ
`struct net_device` と `struct tun_struct` が作られる
`netdev_priv(dev)` で、`net_device` から `tun_struct` が得られる


3. read/write

fd に対して、`read()` すると、`net_device` から読める
fd に対して、`write()` すると、`net_device` に書ける
