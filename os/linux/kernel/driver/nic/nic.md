# NIC Driver

## VLAN

frame受信時点では物理NICがわかっている。そこで、VLAN Tagがあれば、論理ifとして、`skb->dev` に `eth0.10` のような`net_device` に変更する

共通処理側に `skb_vlan_untag()` もありdriverが必ずしも処理しないといけないわけではなさそう
