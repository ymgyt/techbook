# socket

* `socket` socket API
  * `AF_{INET,UNIX,NETLINK,PACKET}` も共通

* `sock` protocol毎の状態をもつ

* `socket(AF_INET, SOCK_STREAM, )`はfdを返す
  * anonymous inodeを sockfsに作る
  * `struct file` の`f_op` は `socket_file-ops`を指す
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

## FD to socket

`fd`
-(fd table)-> `struct file` -> `file->private_data` = `struct socket`
-> `socket->sk` = `struct sock`
-> `sk->sk_prot` = protocol vtable
