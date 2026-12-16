#import "@preview/cetz:0.5.3": canvas, draw

// Linux c03c1a14507d — drivers/net/ethernet/intel/igb/
// typst watch rx-ring.typ rx-ring.svg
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

  // igb.h:319. i denotes the same slot in both arrays, not a fixed index.
  structure(0, 0, 245, 271, "struct igb_ring")
  label(12, 61, "void *desc")
  label(12, 100, "u16 count")
  label(12, 126, "u16 next_to_use")
  label(12, 152, "u16 next_to_clean")
  label(12, 196, "struct igb_rx_buffer")
  label(24, 217, "*rx_buffer_info")
  ptr(105, 61, (286, 61))
  ptr(156, 217, (286, 217))

  // RX descriptor and software buffer-info arrays.
  let slots(y, title, slot) = {
    structure(287, y, 402, 130, title)
    for (x, w, index, bg) in ((294, 49, "[0]", sky),
                             (347, 244, slot, mint),
                             (595, 87, "[count-1]", sky)) {
      panel(x, y + 37, w, 86, bg)
      label(x + w / 2, y + 52, index, center: true, bold: true,
        c: if bg == mint { teal } else { muted })
    }
  }
  slots(0, "union e1000_adv_rx_desc[]", "[i]  rx_desc")
  label(360, 77, "read.pkt_addr", c: copper, bold: true)
  label(360, 105, "wb.upper.length")
  slots(156, "struct igb_rx_buffer[]", "[i]  bi, rx_buffer")
  label(360, 230, "struct page *page", c: teal, bold: true)
  label(360, 250, "dma_addr_t dma", c: copper)
  label(360, 269, "page_offset")


  // igb_main.c:9243, 9058–9070. The NIC reads pkt_addr before write-back.
  panel(755, 48, 127, 58, sand, border: 1pt + copper)
  label(818, 77, "NIC", center: true, bold: true, c: copper)
  ptr(474, 77, (754, 77), c: copper)
  ptr(755, 99, (726, 99), (726, 105), (491, 105), c: muted)
  label(792, 136, "DMA write", c: copper, bold: true)
  panel(727, 212, 117, 36, sky, border: 1pt + rule)
  label(785, 230, "struct page", center: true)
  ptr(505, 230, (726, 230), c: teal)

  // One buffer, two address spaces. No in-band timestamp.
  let base = 347
  let frame = 550
  let end = 908
  panel(base, 366, frame - base, 42, sky)
  panel(frame, 366, end - frame, 42, mint)
  label((base + frame) / 2, 387, "headroom", center: true, c: muted)
  label((frame + end) / 2, 387, "Ethernet frame", center: true, c: teal, bold: true)
  label(12, 329, "read.pkt_addr", c: copper, bold: true)
  label(123, 329, "= cpu_to_le64(bi->dma + bi->page_offset)", c: copper)
  ptr(867, 106, (867, 329), (frame, 329), (frame, 365), c: copper)
  label(12, 443, "pktbuf", c: teal, bold: true)
  label(69, 443, "= page_address(rx_buffer->page) + rx_buffer->page_offset", c: teal)
  ptr(519, 443, (frame, 443), (frame, 409), c: teal)
})
