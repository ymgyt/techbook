# socket

* `socket` socket API
  * `AF_{INET,UNIX,NETLINK,PACKET}` も共通

* `sock` protocol毎の状態をもつ

* `socket(AF_INET, SOCK_STREAM, )`はfdを返す
  * anonymous inodeを sockfsに作る
  * `struct file` の`f_op` は `socket_file-ops`を指す
