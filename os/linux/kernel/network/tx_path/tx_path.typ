#import "/lib/diagram.typ": diagram, record, ptr, label, draw, stroke, colors
#import draw: line, circle

// typst watch --root "$(git rev-parse --show-toplevel)" tx_path.typ tx_path.svg
// Selected calls, not a stack trace. Right-hand records are snapshots.
// One TCP write, clone, IPv4 unicast, warm neighbour, no GSO, no qdisc bypass.
#set text(ligatures: false)
#diagram({
  let blue = rgb("#19587c")
  let muted = rgb("#505b60")
  let small(x, y, s) = label(x, y, text(size: 11pt, fill: muted, s))
  let flow(x, y, u, v) = line((x, -y), (u, -v),
    stroke: stroke + blue, mark: (end: ">", length: 6pt))
  let stage(y, source, calls) = {
    small(24, y, source)
    for (i, fn) in calls.enumerate() {
      let pos = y + 23 * (i + 1)
      circle((6, -pos), radius: 2.6, stroke: none, fill: blue)
      label(24, pos, text(fill: blue, fn), title: true)
    }
  }
  label(0, 0, "TCP / IPv4     TX path     igb", title: true)
  flow(430, 0, 461, 0)
  label(470, 0, "execution")
  ptr(580, 0, (611, 0))
  label(621, 0, "reference")
  small(754, 0, "selected calls and fields")
  line((0, -24), (972, -24), stroke: stroke)

  // The blue spine follows the packet across calls and queue boundaries.
  flow(6, 71, 6, 1098)
  stage(48, "net/socket.c", ("sock_sendmsg_nosec",))
  stage(101, "net/ipv4/af_inet.c", ("inet_sendmsg",))
  stage(154, "net/ipv4/tcp.c", ("tcp_sendmsg", "tcp_sendmsg_locked", "tcp_push"))
  stage(253, "net/ipv4/tcp_output.c",
    ("__tcp_push_pending_frames", "tcp_write_xmit", "__tcp_transmit_skb"))
  stage(352, "net/ipv4/ip_output.c",
    ("ip_queue_xmit", "__ip_queue_xmit", "ip_local_out", "dst_output", "ip_output", "ip_finish_output2"))
  small(113, 444, "include/net/dst.h")
  stage(521, "include/net/neighbour.h", ("neigh_output", "neigh_hh_output"))
  stage(567, "", ("dev_queue_xmit",))
  small(145, 590, "netdevice.h")
  stage(613, "net/core/dev.c",
    ("__dev_queue_xmit", "netdev_core_pick_tx", "__dev_xmit_skb", "dev_qdisc_enqueue", "qdisc_run"))
  small(106, 728, "include/net/pkt_sched.h")
  stage(757, "net/sched/sch_generic.c", ("__qdisc_run", "qdisc_restart", "sch_direct_xmit"))
  stage(856, "net/core/dev.c", ("dev_hard_start_xmit", "xmit_one"))
  stage(932, "include/linux/netdevice.h", ("netdev_start_xmit", "__netdev_start_xmit"))
  stage(1008, "intel/igb/igb_main.c", ("igb_xmit_frame", "igb_tx_queue_mapping", "igb_xmit_frame_ring"))

  // Socket dispatch. inet_csk(sk) and sk refer to the same TCP socket.
  record(260, 70, 198, "struct socket", ("sk", "ops"))
  record(520, 70, 192, "struct sock", ("sk_prot", "sk_write_queue.next"))
  record(766, 70, 206, "struct proto",
    ("tcp_prot", ".sendmsg = tcp_sendmsg"), role: "ops")
  ptr(445, 82, (520, 82))
  ptr(699, 82, (766, 82))
  record(260, 164, 224, "struct proto_ops",
    ("inet_stream_ops", ".sendmsg = inet_sendmsg"), role: "ops")
  ptr(445, 106, (445, 164))

  // tcp_event_new_data_sent moves the original only after transmit returns.
  record(520, 179, 192, "struct sk_buff (orig)", ("head",), role: "data")
  ptr(698, 106, (698, 179))
  record(520, 282, 192, "struct sk_buff  (TX)", ("head", "transport_header"), role: "data")
  flow(534, 203, 534, 255)
  label(548, 229, "skb_clone")
  record(766, 210, 206, "shared head buffer",
    ("headroom / headers", "shinfo: frags[0]"), role: "data")
  record(766, 306, 206, "page fragment", ("TCP payload",), role: "data")
  ptr(959, 246, (959, 306))
  ptr(699, 191, (739, 191), (739, 217), (766, 217))
  ptr(699, 294, (739, 294), (739, 227), (766, 227))
  small(520, 351, "orig: sk_write_queue -> tcp_rtx_queue on successful return")
  record(260, 256, 224, "inet_csk(sk)", ("icsk_af_ops",))
  record(260, 328, 239, "ipv4_specific", (".queue_xmit = ip_queue_xmit",), role: "ops")
  ptr(461, 268, (461, 328))

  // skb_dst() strips the tag. rt->dst is embedded, not a pointer.
  record(260, 408, 190, "struct sk_buff  (TX)",
    ("network_header", "_skb_refdst", "dev"), role: "data")
  record(520, 408, 212, "struct rtable",
    ("dst.output = ip_output", "dst.dev", "rt_gw4"))
  ptr(437, 444, (478, 444), (478, 420), (520, 420))
  small(453, 392, "skb_dst")
  record(766, 408, 206, "struct neighbour",
    ("primary_key", "hh.hh_data", "dev"))
  small(766, 501, "lookup: dev + next hop IP")
  small(260, 501, "ip_output sets skb->dev")
  // Header cache hit: skb->data now points at the Ethernet header.
  record(260, 550, 224, "struct sk_buff  (TX)", ("data",), role: "data")
  small(260, 597, "__skb_push(skb, hh_len)")
  ptr(471, 562, (615, 562))
  label(615, 541, "skb->data", title: true)
  let start = 615
  for (s, w) in (("Ethernet", 85), ("IPv4", 60), ("TCP", 54), ("payload (frags)", 158)) {
    draw.rect((start, -557), (start + w, -585), stroke: stroke, fill: colors.data)
    label(start + 10, 571, s)
    start += w
  }

  // All three dev pointers identify the same interface.
  record(520, 641, 212, "struct net_device",
    ("_tx", "real_num_tx_queues", "features", "netdev_ops"))
  ptr(719, 444, (745, 444), (745, 518), (983, 518), (983, 597), (692, 597), (692, 641))
  ptr(437, 468, (501, 468), (501, 677), (520, 677))
  ptr(959, 468, (996, 468), (996, 612), (713, 612), (713, 641))
  record(260, 641, 224, "struct sk_buff  (TX)",
    ("mac_header", "queue_mapping = i"), role: "data")
  record(778, 641, 194, "struct netdev_queue",
    ("qdisc",))
  ptr(719, 653, (778, 653))

  // fq_codel example. Qdisc caches enqueue and dequeue from Qdisc_ops.
  record(778, 762, 194, "struct Qdisc", ("ops", "enqueue", "dequeue"))
  ptr(959, 653, (959, 762))
  small(778, 685, "txq = &dev->_tx[i]")
  record(484, 790, 246, "struct Qdisc_ops",
    ("fq_codel_qdisc_ops", ".enqueue = fq_codel_enqueue",
      ".dequeue = fq_codel_dequeue"), role: "ops")
  ptr(782, 774, (752, 774), (752, 802), (730, 802))
  small(260, 705, "q->enqueue(skb, q, ...)")
  small(260, 803, "dequeue_skb()")
  small(260, 821, "  q->dequeue(q)")

  // ndo_start_xmit resolves through igb_netdev_ops, registered in igb_probe.
  record(260, 933, 292, "struct net_device_ops",
    ("igb_netdev_ops", ".ndo_start_xmit = igb_xmit_frame"), role: "ops")
  ptr(524, 725, (455, 725), (455, 933))
  record(590, 933, 168, "struct igb_adapter", ("netdev", "tx_ring[i]"))
  record(810, 957, 162, "struct igb_ring", ("queue_index = i", "desc"))
  ptr(745, 969, (810, 969))
  label(590, 889, "adapter = netdev_priv(netdev)")
  small(590, 1054, "i = skb->queue_mapping")
  label(260, 1031, "ndo_start_xmit(skb, netdev)", title: true)
  label(590, 1077, "ring = adapter->tx_ring[i]", title: true)
})
