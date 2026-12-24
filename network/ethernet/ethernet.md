# Ethernet

* header:  14   byte
* payload: 1500 byte
* fcs:     4    byte

## Header

14byte
* Dest MAC(6 byte)
* SRC  MAC(6 byte)
* 802.1Q VLAN(4 byte)
  * optional
  * ether type の位置に識別子があるのでわかる
* Ether type(2 byte)
  * payloadにある上位プロトコル
  * 0x0800: IPv4
  * 0x0806: ARP


## Jumbo Frame


