# NIC Driver

## VLAN

frame受信時点では物理NICがわかっている。そこで、VLAN Tagがあれば、論理ifとして、`skb->dev` に `eth0.10` のような`net_device` に変更する

共通処理側に `skb_vlan_untag()` もありdriverが必ずしも処理しないといけないわけではなさそう


## Packet受信

1. Driver がホストメモリを確保
  * RX Descriptor Ring
  * Packet buffer

2. Driver が MMIO で RX Descriptor Ring の DMA アドレスを NIC のレジスタに書き込む

3. NIC が DMA Read で descriptor を取得
   → Packet Buffer のアドレスを知る

4. Ethernet パケットが到着

5. NIC が DMA Write で Packet Buffer に書き込む

6. NIC が descriptor の完了状態を更新

7. NIC が割り込みを発生させる


## RSS

Receive Side Scaling

* NIC内にMulti Queueがある場合に、4tuple(src/dst IP src/dst Port) でhashとって、packetの受信queueを振り分けること


## RPS

Receive Packet Steering


## TSO

TCP Segmentation Offload

誰がuserspaceのbufferをpacketで送信できる単位(MTU)に分割するか？に対して、NICで実装すること
