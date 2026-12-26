# BPF hooks

## Network

| できること                                          | Program type | Attach type          | Kernel の実装               |
|-----------------------------------------------------|--------------|----------------------|-----------------------------|
| 送信する TCP パケットに独自の TCP option を追加する | `SOCK_OPS`   | `CGROUP_SOCK_OPS`    | `bpf_skops_write_hdr_opt()` |
| cgroup 単位で送信パケットを許可・拒否する           | `CGROUP_SKB` | `CGROUP_INET_EGRESS` | `ip_finish_output()`        |
