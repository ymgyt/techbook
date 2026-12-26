# socket

* `socket` socket API
  * `AF_{INET,UNIX,NETLINK,PACKET}` も共通

* `sock` protocol毎の状態をもつ

* `socket(AF_INET, SOCK_STREAM, )`はfdを返す
  * anonymous inodeを sockfsに作る
  * `struct file` の`f_op` は `socket_file_ops`を指す
  * `file->private_data`は`struct socket`

`include/linux/net.h`
```c
struct socket {
  socket_state            state;
  short                   type;
  unsigned long           flags;
  struct file             *file;   /* VFS の file を指し返す */
  struct sock             *sk;     /* プロトコル側の状態 */
  const struct proto_ops  *ops;    /* BSD API の関数テーブル */
  struct socket_wq        wq;      /* 待ちキュー */
};
```

## fd から socket と sock をたどる

![TCP/IPv4 の fd、file、socket、sock と各操作テーブルの参照関係](./socket/socket_fd_and_ops.svg)

`socket(AF_INET, SOCK_STREAM, IPPROTO_TCP)` が fd 3 を返した例。
上段の `fdtable` の `fd[3]` から `struct file` を取得し、
`file->private_data` で `struct socket`、`socket->sk` で `struct sock` に到達する。

下段は各構造体が参照する操作テーブル。矢印はポインタの参照先を表す。

* `file->f_op` は VFS の操作を受ける `socket_file_ops` を指す。
* `socket->ops` は IPv4 の stream socket 用の `inet_stream_ops` を指す。
* `sk->sk_prot` は TCP の実装を持つ `tcp_prot` を指す。
## TCP socket の埋め込み構造

![TCP socket の先頭を指す 4 つのポインタと、tcp_prot と ipv4_specific への参照](./socket/socket_type_hierarchy.svg)

各構造体の先頭に次の構造体が埋め込まれているため、`sk`、`inet`、`icsk`、`tp` は同じアドレスを指す。
