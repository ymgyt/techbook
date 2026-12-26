# Trace events

## net

### `net:net_dev_queue`

* どの interface にどれくらいの長さの skb が送られようとしているか
* 観測位置 `net/core/dev.c` の `__dev_queue_xmit()`
  * TX queue を選択し、`q->enqueue` の有無を判定する直前
* 記録される情報
  * `name` 送信 interface 名
  * `skbaddr` skb のアドレス
  * `len` skb の長さ (bytes)
  * `net_cookie` network namespace の識別子
* 定義 `include/trace/events/net.h` の `net_dev_template` と `DEFINE_EVENT`

### `net:net_dev_start_xmit`

* driver に渡す直前の skb から、選択された TX queue や offload の設定を確認できる
* 観測位置 `net/core/dev.c` の `xmit_one()`
  * `netdev_start_xmit()` を呼ぶ直前
* 記録される情報
  * `name` 送信 interface 名
  * `queue_mapping` skb に記録された TX queue 番号
  * `skbaddr` skb のアドレス
  * `len` skb の全長、`data_len` そのうち non-linear 部分の長さ (bytes)
  * `protocol` Ethernet では EtherType
  * `network_offset` `transport_offset` は `skb->data` から各 header までの距離 (bytes)
  * `transport_offset_valid` transport header の位置が設定済みか
  * `ip_summed` checksum の処理状態
  * `gso_size` `gso_segs` `gso_type` は GSO の segment サイズ、segment 数、種別
  * `tx_flags` `skb_shared_info` の送信フラグ
  * `vlan_tagged` skb のメタデータに VLAN tag があるか
  * `vlan_proto` `vlan_tci` は VLAN の protocol と tag control information
  * `net_cookie` network namespace の識別子
* 定義 `include/trace/events/net.h` の `TRACE_EVENT(net_dev_start_xmit, ...)`

### `net:net_dev_xmit`

* driver の `ndo_start_xmit()` の戻り値を確認できる。NIC の送信完了はここでは分からない
* 観測位置 `net/core/dev.c` の `xmit_one()`
  * `netdev_start_xmit()` から戻った直後
* 記録される情報
  * `rc` driver の戻り値 (`NETDEV_TX_OK`, `NETDEV_TX_BUSY` など)
  * `name` 送信 interface 名
  * `skbaddr` skb のアドレス
  * `len` driver を呼ぶ前に保存した skb の長さ (bytes)
  * `net_cookie` network namespace の識別子
* 定義 `include/trace/events/net.h` の `TRACE_EVENT(net_dev_xmit, ...)`

## napi

### `napi:napi_poll`

* driver が 1 回の poll で返した処理量を budget と比較できる
* 観測位置 `net/core/dev.c` の `__napi_poll()` など
  * `n->poll()` (igb では `igb_poll()`) から戻った直後
* 記録される情報
  * `napi` 対象の `struct napi_struct` のアドレス
  * `dev_name` interface 名。device が紐づいていなければ `(no_device)`
  * `work` driver の poll の戻り値
  * `budget` poll に渡した RX 処理数の上限。`__napi_poll()` では `n->weight`
* 定義 `include/trace/events/napi.h` の `TRACE_EVENT(napi_poll, ...)`

## qdisc

### `qdisc:qdisc_enqueue`

* どの interface のどの Qdisc に skb が enqueue されたか
* 観測位置 `net/core/dev.c` の `dev_qdisc_enqueue()`
  * `q->enqueue()` の結果が `NET_XMIT_SUCCESS` のとき。enqueue を省略した場合は発火しない
* 記録される情報
  * `ifindex` 送信 interface の index
  * `handle` Qdisc の識別子
  * `parent` Qdisc の取り付け先の識別子
  * `skbaddr` skb のアドレス
  * `qdisc` 対象の `struct Qdisc` のアドレス
  * `txq` 対象の `struct netdev_queue` のアドレス
* 定義 `include/trace/events/qdisc.h` の `TRACE_EVENT(qdisc_enqueue, ...)`
