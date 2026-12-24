#import "/lib/diagram.typ": diagram, record, ptr

// typst watch --root "$(git rev-parse --show-toplevel)" socket_fd_and_ops.typ socket_fd_and_ops.svg
// TCP/IPv4, selected fields only.
#diagram({
  // current->files->fdt->fd[3]
  record(0, 0, 154, "struct task_struct", ("files",))
  record(208, 0, 158, "struct files_struct", ("fdt",))
  record(420, 0, 124, "struct fdtable", ("fd",))
  record(598, 0, 140, "struct file *[]", ("[2]", "[3]", "[4]"))
  ptr(142, 12, (208, 12))
  ptr(354, 12, (420, 12))
  ptr(532, 12, (598, 12))
  ptr(603, 36, (575, 36), (575, 61), (190, 61), (190, 112))

  // net/socket.c, include/linux/net.h, include/net/sock.h
  record(0, 112, 220, "struct file", ("private_data", "f_op"))
  record(300, 112, 168, "struct socket", ("sk", "file", "ops"))
  record(548, 112, 190, "struct sock", ("sk_socket", "sk_prot"))
  ptr(208, 124, (300, 124))
  ptr(305, 148, (220, 148))
  ptr(456, 124, (548, 124))
  ptr(553, 132, (522, 132), (522, 148), (468, 148))

  // net/socket.c, net/ipv4/af_inet.c, net/ipv4/tcp_ipv4.c
  record(0, 255, 250, "struct file_operations",
    ("socket_file_ops", ".read_iter  = sock_read_iter", ".write_iter = sock_write_iter"), role: "ops")
  record(286, 255, 208, "struct proto_ops",
    ("inet_stream_ops", ".recvmsg = inet_recvmsg", ".sendmsg = inet_sendmsg"), role: "ops")
  record(538, 255, 200, "struct proto",
    ("tcp_prot", ".recvmsg = tcp_recvmsg", ".sendmsg = tcp_sendmsg"), role: "ops")
  ptr(202, 148, (202, 255))
  ptr(438, 172, (438, 255))
  ptr(697, 148, (697, 255))
})
