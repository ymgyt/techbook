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
