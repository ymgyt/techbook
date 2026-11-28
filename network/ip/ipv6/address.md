# IPv6 Address

## Text notation

* drop leading zeros in each group
  * `2001:0db8:0000:0000:0000:0000:0000:0001`
  * `2001:db8:0:0:0:0:0:1`

* 一番長い0の連続を`::` にする
  * `2001:db8:0:0:0:0:0:1`
  * `2001:db8::1`

* `::`: 128bit 全部zero


## SLAAC

* 上位64bit: network prefix
* 下位64bit: Interface id


## Link local

* `fe80::/64`: link local address
  * `fe80::/10` とも? 本質的には同じ
* routerを超えない
