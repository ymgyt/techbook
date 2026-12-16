#import "@preview/cetz:0.5.3": canvas, draw

// Linux c03c1a14507d — drivers/net/ethernet/intel/igb/
// typst watch overview.typ overview.svg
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

  // igb_probe: netdev_priv(netdev) yields the per-device adapter.
  structure(0, 0, 233, 30, "struct net_device")
  label(45, 51, "netdev_priv(netdev)", c: muted)
  ptr(25, 30, (25, 72))
  structure(0, 73, 233, 608, "struct igb_adapter")
  label(13, 122, "num_q_vectors")
  label(13, 146, "igb_q_vector *q_vector[]", bold: true)

  // I210 with four active queue pairs. Expand only q_vector[3].
  for i in range(4) {
    let y = 160 + i * 44
    let expanded = i == 3
    let fg = if expanded { teal } else { muted }
    panel(13, y, 207, 36, if expanded { mint } else { sky })
    label(25, y + 18, "q_vector[" + str(i) + "]", c: fg, bold: true)
    if not expanded {
      panel(288, y, 325, 36, sky, border: 1pt + rule)
      label(298, y + 18, "igb_q_vector", bold: true)
      for (j, name) in ("napi", "TX", "RX").enumerate() {
        let x = 417 + j * 65
        panel(x, y + 5, 57, 26, if j == 2 { mint } else { white })
        label(x + 28, y + 18, name, center: true, c: if j == 2 { teal } else { ink })
      }
    }
    ptr(166, y + 18, (287, y + 18), c: fg)
  }
  // Adapter-wide ring indices differ from the local ring[] indices.
  for (name, y, fg, bg) in (("tx", 392, muted, sky), ("rx", 550, teal, mint)) {
    label(13, y, "igb_ring *" + name + "_ring[]", c: fg, bold: true)
    for i in range(4) {
      let row = y + 27 + i * 29
      panel(13, row - 13, 207, 26, if i == 3 { bg } else { white })
      label(25, row, name + "_ring[" + str(i) + "]", c: if i == 3 { fg } else { muted })
    }
  }

  structure(288, 292, 325, 382, "struct igb_q_vector")
  label(302, 340, "igb_adapter *adapter")
  ptr(297, 340, (234, 340))
  panel(301, 357, 298, 44, sky)
  label(312, 370, "napi_struct napi", bold: true)
  label(327, 389, "poll = igb_poll")
  for (name, y, bg, fg) in (("rx", 408, mint, teal), ("tx", 455, sky, muted)) {
    panel(301, y, 298, 41, bg)
    label(312, y + 12, "igb_ring_container " + name, c: fg, bold: true)
    label(327, y + 30, "igb_ring *ring", c: fg)
  }
  label(302, 513, "igb_ring ring[]", bold: true)
  panel(301, 526, 298, 31, sky)
  label(313, 542, "ring[0]  (TX)", c: muted)
  panel(301, 564, 298, 98, mint)
  label(313, 577, "ring[1]  (RX)", c: teal, bold: true)
  label(327, 599, "void *desc")
  label(327, 622, "igb_rx_buffer *rx_buffer_info")
  label(327, 645, "next_to_clean   next_to_use")

  ptr(121, 506, (256, 506), (256, 542), (300, 542))
  ptr(121, 664, (259, 664), (259, 604), (300, 604), c: teal)
  ptr(449, 485, (479, 485), (479, 525))
  ptr(449, 438, (585, 438), (585, 563), c: teal)
  // Both arrays use the same index i. Show field names, not example values.
  let array(y, title, fields) = {
    let h = 43 + fields.len() * 23
    structure(676, y, 241, h, title)
    panel(684, y + 36, 34, h - 43, mint)
    label(689, y + 48, "[i]", c: teal)
    for (i, field) in fields.enumerate() {
      label(729, y + 48 + i * 23, field)
    }
  }
  array(160, "union e1000_adv_rx_desc[]", (
    "read.pkt_addr", "read.hdr_addr", "wb.upper.status_error", "wb.upper.length", "wb.upper.vlan",
  ))
  array(375, "struct igb_rx_buffer[]", (
    "dma_addr_t dma", "page_offset", "pagecnt_bias", "struct page *page",
  ))
  ptr(420, 599, (640, 599), (640, 175), (675, 175))
  ptr(568, 622, (658, 622), (658, 390), (675, 390))
  panel(727, 536, 138, 30, sky, border: 1pt + rule)
  label(796, 551, "struct page", center: true)
  ptr(844, 503, (844, 535))
})
