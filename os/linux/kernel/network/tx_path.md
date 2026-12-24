# TX Path

TCP 送信path

1. userspace -> socket
2. TCP write queue
3. TCP transit decision
4. IP + Netfilter
5. neighbour + device queue
6. qdisc -> driver -> NIC
