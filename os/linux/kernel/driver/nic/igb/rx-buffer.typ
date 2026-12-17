#import "@preview/cetz:0.5.3": canvas, draw

// Linux c03c1a14507d — drivers/net/ethernet/intel/igb/
// typst watch rx-buffer.typ rx-buffer.svg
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

  // igb_main.c:8664–8704. Single linear frame, with XDP metadata, no timestamp.
  // Boundaries are symbolic, not byte offsets. Both views share these coordinates.
  let head = 84
  let meta = 218
  let data = 348
  let purple = rgb("#6941a5")
  let tail = 596
  let end = 782
  let limit = 996
  let copper = rgb("#984502")
  let sand = rgb("#fff0d5")
  let span(a, b, y, title, color) = {
    let mid = (a + b) / 2 - if b == limit { 65 } else { 0 }
    let gap = title.len() * 4 + 10
    for (x, stop) in ((a, mid - gap), (b, mid + gap)) {
      line((x, -y + 5), (x, -y - 5), stroke: 1pt + color)
      line((x, -y), (stop, -y), stroke: 1pt + color)
    }
    label(mid, y, title, c: color, center: true, bold: true)
  }

  structure(0, 0, 690, 70, "struct xdp_buff")
  for (x, name, color) in (
    (head, "data_hard_start", muted),
    (meta, "data_meta", purple),
    (data, "data", teal),
    (tail, "data_end", teal),
  ) {
    label(x, 49, name, center: true, c: color, bold: true)
    ptr(x, 64, (x, 136), c: color)
  }

  // napi_build_skb(xdp->data_hard_start, truesize)
  span(head, limit, 89, "truesize", muted)
  span(meta, data, 115, "metasize", purple)
  for (a, b, title, bg, fg) in (
    (head, meta, "", sky, muted),
    (meta, data, "metadata", rgb("#eee6fc"), purple),
    (data, tail, "Ethernet frame", mint, teal),
    (tail, end, "tailroom", sky, muted),
    (end, limit, "struct skb_shared_info", sand, copper),
  ) {
    panel(a, 137, b - a, 61, bg, border: 0.8pt + rule)
    label((a + b) / 2, if a == end { 154 } else { 167 }, title, center: true, c: fg, bold: true)
  }

  // skb_reserve() positions data; __skb_put() advances the linear tail.
  // Use accessors because tail and end can be stored as offsets.
  label((end + limit) / 2, 180, "meta_len = metasize", center: true, c: purple)
  span(head, data, 228, "headroom", muted)
  span(data, tail, 228, "skb->len", teal)
  panel(0, 264, 890, 108, white, border: 1pt + rule)
  panel(0, 342, 890, 30, ink)
  label(12, 357, "struct sk_buff", c: white, bold: true)
  for (x, name, color) in (
    (head, "head", muted),
    (data, "data", teal),
    (tail, "tail", teal),
    (end, "end", copper),
  ) {
    label(x, 285, name, center: true, c: color, bold: true)
    ptr(x, 270, (x, 199), c: color)
  }
  label(head, 306, "skb->head", center: true, c: muted)
  label(data, 306, "skb->data", center: true, c: muted)
  label(tail, 306, "skb_tail_pointer(skb)", center: true, c: muted)
  label(end, 306, "skb_end_pointer(skb)", center: true, c: copper)
  label(end, 327, "skb_shinfo(skb)", center: true, c: copper)

  // net/core/skbuff.c:395–403, include/linux/skbuff.h:273.
  label(336, 357, "skb->truesize = truesize + SKB_DATA_ALIGN(sizeof(struct sk_buff))", c: white)
})
