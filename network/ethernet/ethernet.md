# Ethernet

## Header

14byte
* Dest MAC(6 byte)
* SRC  MAC(6 byte)
* Ether type(2 byte)
  * payloadにある上位プロトコル
  * 0x0800: IPv4
  * 0x0806: ARP
