#import "@preview/cetz:0.5.3": canvas, draw

// Linux c03c1a14507d — include/linux/netdevice.h, include/net/net_namespace.h, net/core/dev.c
// typst watch packet-type.typ packet-type.svg
// Coordinates are in points, with y increasing downwards.
#set page(width: auto, height: auto, margin: 6pt, fill: white)
#set text(font: "DejaVu Sans Mono", size: 13pt)
#let ink = rgb("#142e46")
#let muted = rgb("#49647b")
#let rule = rgb("#bccddb")
#let sky = rgb("#edf4fa")
#let teal = rgb("#006e65")
#let mint = rgb("#d6f4e9")

#canvas(length: 1pt, {
  import draw: *
  let panel(x, y, w, h, bg, border: none) = {
    rect((x, -y), (x + w, -y - h), fill: bg, stroke: border)
  }
  let label(x, y, s, c: ink, bold: false, center: false) = {
    content((x, -y), anchor: if center { "center" } else { "west" },
      text(fill: c, weight: if bold { "bold" } else { "regular" }, s))
  }
  let ptr(x, y, ..points, c: muted) = {
    circle((x, -y), radius: 2.4, fill: c, stroke: none)
    line((x, -y), ..points.pos().map(p => (p.first(), -p.last())),
      stroke: 1.35pt + c, mark: (end: ">", length: 7pt))
  }
  let structure(x, y, w, h, title) = {
    panel(x, y, w, h, white, border: 1pt + rule)
    panel(x, y, w, 30, ink)
    label(x + 12, y + 15, title, c: white, bold: true)
  }

  let copper = rgb("#984502")
  let sand = rgb("#fff0d5")

  // ptype_head(): show one unbound AF_PACKET socket with no RX ring.
  let right = 393
  let width = 351
  for (y, name) in ((0, "net"), (124, "net_device")) {
    structure(0, y, 303, 108, "struct " + name)
    for (i, field) in ("ptype_all", "ptype_specific").enumerate() {
      let row = y + 52 + i * 33
      let tap = y == 0 and i == 0
      panel(9, row - 14, 285, 28, if tap { sand } else { sky })
      label(19, row, "struct list_head " + field,
        bold: tap, c: if tap { copper } else { ink })
    }
  }
  structure(right, 0, width, 232, "struct packet_sock")
  panel(right + 10, 39, width - 20, 182, sky)
  label(right + 21, 55, "struct packet_type prot_hook", bold: true)
  panel(right + 20, 74, width - 40, 26, sand)
  label(right + 30, 87, "struct list_head list", c: copper, bold: true)
  for (i, s) in (".type = htons(ETH_P_ALL)", ".dev = NULL",
    ".af_packet_net = sock_net(sk)", ".func = packet_rcv", ".list_func = NULL").enumerate() {
    label(right + 30, 115 + 23 * i, s)
  }
  ptr(282, 52, (348, 52), (348, 87), (right + 19, 87), c: copper)

  // Selected list members, not a guarantee of insertion order.
  let top = 252
  let row(i) = top + 52 + i * 26
  structure(0, top, 303, 461, "struct list_head ptype_base[16]")
  for i in range(16) {
    let ip = i == 0
    let types = ("0": "0x0800", "6": "0x0806", "13": "0x86DD")
    let active = str(i) in types
    let y = row(i)
    panel(9, y - 12, 285, 24, if ip { mint } else if active { sky } else { white })
    label(19, y, "ptype_base[" + str(i) + "]", bold: active,
      c: if ip { teal } else if active { ink } else { muted })
    if active {
      label(200, y, types.at(str(i)), c: if ip { teal } else { muted })
    }
  }

  // net/ipv4/af_inet.c, net/ipv4/arp.c, net/ipv6/af_inet6.c
  let handler(i, y, name, ether, func, batch) = {
    let fg = if i == 0 { teal } else { muted }
    let bg = if i == 0 { mint } else { sky }
    structure(right, y, width, 139, "struct packet_type " + name + "_packet_type")
    panel(right + 10, y + 39, width - 20, 26, bg)
    label(right + 20, y + 52, "struct list_head list", c: fg, bold: true)
    label(right + 20, y + 80, ".type = cpu_to_be16(ETH_P_" + ether + ")")
    label(right + 20, y + 103, ".func = " + func)
    label(right + 20, y + 125, ".list_func = " + batch, c: fg, bold: i == 0)
    ptr(282, row(i), (348, row(i)), (348, y + 52), (right + 9, y + 52), c: fg)
  }
  handler(0, top, "ip", "IP", "ip_rcv", "ip_list_rcv")
  handler(6, top + 156, "arp", "ARP", "arp_rcv", "NULL")
  handler(13, top + 322, "ipv6", "IPV6", "ipv6_rcv", "ipv6_list_rcv")
})
