# TX Path

TCP 送信path

1. userspace -> socket
2. TCP write queue
3. TCP transit decision
4. IP + Netfilter
5. neighbour + device queue
6. qdisc -> driver -> NIC

![TCP/IPv4 の送信経路と socket から igb の TX ring までの参照関係](./tx_path/tx_path.svg)
