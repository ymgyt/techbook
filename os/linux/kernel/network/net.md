# net

network namespaceを表現する `struct net`

* `struct net init_net` 初期のns
* `current->nsproxy->net_ns` でtask毎のnsを参照
