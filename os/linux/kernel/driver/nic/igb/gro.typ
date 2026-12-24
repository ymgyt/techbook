#import "@preview/cetz:0.5.3": canvas, draw

// Linux c03c1a14507d — include/linux/netdevice.h, include/net/gro.h, net/core/gro.c
// typst watch gro.typ gro.svg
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


  // The gro_node is embedded in q_vector->napi.
  structure(0, 0, 433, 496, "struct napi_struct napi")
  panel(12, 42, 409, 442, sky, border: 1pt + rule)
  label(25, 61, "struct gro_node gro", bold: true)

  // Align the eight low bits with their corresponding gro_list buckets.
  let buckets = 8
  let row(i) = 124 + 36 * i
  label(25, 94, "bitmask", bold: true)
  label(111, 94, "struct gro_list hash[8]", bold: true)
  for i in range(buckets) {
    let y = row(i)
    let active = i == 1 or i == 5
    let fg = if active { teal } else { muted }
    let bg = if active { mint } else { white }
    panel(25, y - 14, 69, 28, bg)
    label(59, y, "bit " + str(i), center: true, c: fg, bold: active)
    panel(110, y - 14, 298, 28, bg)
    label(120, y, "hash[" + str(i) + "]", c: fg, bold: active)
    label(196, y, "count", c: fg)
    label(265, y, "list_head list", c: fg, bold: active)
  }

  // gro_normal_one() links skb->list to rx_list and adds segs to rx_count.
  panel(25, 408, 383, 32, sand)
  label(36, 424, "rx_count", c: copper)
  label(243, 424, "list_head rx_list", c: copper, bold: true)
  label(36, 462, "cached_napi_id", c: muted)

  // Show the next direction only, including the return to the list head.
  let chain(y, n, fg, bg) = {
    let x = 487
    let step = 211
    let w = 158
    for i in range(n) {
      let left = x + step * i
      structure(left, y - 51, w, 74, "struct sk_buff")
      panel(left + 7, y - 14, w - 14, 28, bg)
      label(left + 15, y, "list_head list", c: fg, bold: true)
      let start = if i == 0 { 397 } else { left - step + w - 14 }
      ptr(start, y, (left + 6, y), c: fg)
      label(left - 23, y - 12, "next", c: fg, center: true)
    }
    let last = x + (n - 1) * step + w - 14
    ptr(last, y, (last + 37, y), (last + 37, y + 37),
      (453, y + 37), (453, y + 10), (408, y + 10), c: fg)
    label(last - 7, y + 49, "next", c: fg, center: true)
  }
  chain(row(1), 2, teal, mint)
  chain(row(5), 1, teal, mint)
  chain(424, 2, copper, sand)
})
