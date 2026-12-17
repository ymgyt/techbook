# Ethernet

* header:  14   byte
* payload: 1500 byte
* fcs:     4    byte

## Header

14byte
* Dest MAC(6 byte)
* SRC  MAC(6 byte)
* Ether type(2 byte)
  * payloadにある上位プロトコル
  * 0x0800: IPv4
  * 0x0806: ARP


## Jumbo Frame


