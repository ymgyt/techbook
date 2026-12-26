#import "/lib/diagram.typ": diagram, record, ptr, label, stroke, draw
#import draw: rect, line

// typst watch --root "$(git rev-parse --show-toplevel)" socket_type_hierarchy.typ socket_type_hierarchy.svg
// TCP/IPv4. Every nested struct is the first member of its parent.
// The left edge is offset 0. Fields are selected, not drawn to scale.
#diagram({
  let origin = 210
  let step = 34
  let table = 642
  let layer(depth, base, expr, decl, fields) = {
    let top = depth * step
    let right = 594 - depth * 16
    label(0, top - 13, expr)
    label(origin + 12, top - 13, decl, title: true)
    rect((origin, -top), (right, -base), stroke: stroke, fill: white)
    for (i, field) in fields.enumerate() {
      let y = base - (fields.len() - i) * 26
      if y > top {
        line((origin, -y), (right, -y), stroke: stroke)
      }
      label(origin + 12, y + 13, field)
    }
  }

  // include/linux/tcp.h, include/net/{inet_connection_sock,inet_sock,sock}.h
  layer(0, 388, "tp   = tcp_sk(sk)", "struct tcp_sock", ("write_seq", "rcv_nxt", "snd_nxt"))
  layer(1, 310, "icsk = inet_csk(sk)", "struct inet_connection_sock inet_conn",
    ("icsk_accept_queue", "icsk_af_ops"))
  layer(2, 258, "inet = inet_sk(sk)", "struct inet_sock icsk_inet",
    ("inet_saddr", "inet_sport"))
  layer(3, 206, "sk", "struct sock sk",
    ("__sk_common.skc_dport", "__sk_common.skc_prot", "sk_receive_queue", "sk_write_queue"))

  // These field names are macros. Both resolve inside the embedded sock.
  label(0, 115, "inet->inet_dport")
  label(0, 141, "sk->sk_prot")
  label(0, 297, "icsk->icsk_af_ops")

  // net/ipv4/tcp_ipv4.c: tcp_prot and ipv4_specific.
  record(table, 105, 328, "struct proto",
    ("tcp_prot", ".sendmsg = tcp_sendmsg", ".recvmsg = tcp_recvmsg"), role: "ops")
  ptr(410, 141, (table, 141))
  record(table, 261, 328, "struct inet_connection_sock_af_ops",
    ("ipv4_specific", ".queue_xmit = ip_queue_xmit", ".net_header_len = sizeof(struct iphdr)"), role: "ops")
  ptr(410, 297, (table, 297))
  label(0, 422, "Same address")
  label(origin + 12, 422, "tp, icsk, inet, sk   (all at offset 0)")
})
