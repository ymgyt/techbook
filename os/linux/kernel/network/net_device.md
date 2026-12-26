# net_device

network interface(NIC)の抽象化

## igb の TX path

* `netdev_ops`
  * network stack から device driver の処理を呼び出すための関数テーブルへのポインタ
  * igb では `&igb_netdev_ops` が入る
  * `netdev_start_xmit()` がこのテーブルを取得し、
    `__netdev_start_xmit()` が `ndo_start_xmit` 経由で `igb_xmit_frame()` を呼ぶ
* `header_ops`
  * link layer の header を作成・解析するための関数テーブルへのポインタ
  * Ethernet では `&eth_header_ops` が入る
  * `neigh_hh_init()` が `cache` 経由で `eth_header_cache()` を呼び、
    Ethernet header を neighbour にキャッシュする
* `priv_flags`
  * device の特性を kernel 内部で表すビットフラグ
  * igb では `IFF_XMIT_DST_RELEASE` などのビットが立っている
  * `__dev_queue_xmit()` が `IFF_XMIT_DST_RELEASE` を見て、
    skb が持つ経路情報への参照を送信前に手放せるか判断する
* `real_num_tx_queues`
  * 実際に使用する TX queue の数
  * igb では `adapter->num_tx_queues` の値が入る
  * `netdev_core_pick_tx()` が送信 queue を選ぶ際に参照する。
    igb では 1 本なら queue 0 を使い、複数なら `netdev_pick_tx()` で選ぶ
