# skb

![memory_layout](skb/skb_memory_layout.svg)

`sk_buff`

* liner data
  * head: 確保したbufferの先頭
  * data: data操作の先頭
  * tail: data操作の末尾
  * end : 確保したbufferの末尾

* page view: `frags[]`で複数のbuffer viewを保持
* `frag_list`: 自身が表現しているpacket(frame)を構成するための次のskbへの参照
  * `prev`, `next` でもskb間の関係を表現できて紛らわしい
  * `frag_list` はあくまで自身のdataの延長?

## Buffer ops

![buffer_ops](skb/skb_buffer_ops.svg)

* `skb_reserve(skb,n)`
  * headroomを確保する。
  * data, tail += n

* `skb_put(skb,n)`
  * tail側にデータを追加
  * tail += n

* `skb_push(skb,n)`
  * dataの先頭に追加. headerを詰めるときに使う
  * data -= n

* `skb_pull(skb,n)`
  * dataからn byte取得
  * data += n

## Clone Copy

![osp](skb/skb_ops.svg)

* `skb_clone()`
  * skbだけを作成し、同じbuffer を参照する

* `skb_copy()`
  * skb, buffer を作成
  * shared_info.fragsは共有しない

* `pskb_copy()`
  * skb, buffer を作成
  * shared_info.frags は同じpayload(page)を参照
