#import "/lib/diagram.typ": diagram, record, ptr, label, stroke, colors, draw
#import draw: rect, line, content

// typst watch --root "$(git rev-parse --show-toplevel)" skb_memory_layout.typ skb_memory_layout.svg
// include/linux/skbuff.h (Basic sk_buff geometry), net/core/skbuff.c (skb_copy_bits).
// Positions are symbolic. tail and end denote the addresses returned by the accessors.
#diagram({
  let center(x, y, s) = content((x, -y), anchor: "center", s)
  let region(a, b, y, h, name, data: false) = {
    rect((a, -y), (b, -y - h), stroke: stroke, fill: if data { colors.data } else { white })
    center((a + b) / 2, y + h / 2, name)
  }
  let span(a, b, y, name) = {
    let mid = (a + b) / 2
    let gap = name.len() * 3.9 + 7
    for (x, stop) in ((a, mid - gap), (b, mid + gap)) {
      line((x, -y + 5), (x, -y - 5), stroke: stroke)
      line((x, -y), (stop, -y), stroke: stroke)
    }
    center(mid, y, name)
  }

  // A and B are separate entries in the same queue.
  let head = 42
  let data = 190
  let tail = 430
  let end = 572
  let limit = 938
  record(0, 0, 685, "struct sk_buff   A", ("", ""), role: "data")
  record(800, 0, 138, "struct sk_buff   B", ("next = Q", "prev"), role: "data")
  label(12, 12, "prev = Q")
  record(295, -72, 326, "struct sk_buff_head   Q", ("next = A                  prev = B",))
  ptr(314, -49, (314, 0))
  ptr(590, -60, (963, -60), (963, 12), (938, 12))
  label(620, 12, "next")
  ptr(671, 12, (800, 12))
  ptr(805, 36, (685, 36))
  for (x, name) in ((head, "head"), (data, "data"), (tail, "tail"), (end, "end")) {
    center(x, 36, name)
    ptr(x, 47, (x, 111))
  }
  label(tail - 171, 68, "skb_tail_pointer(A)")
  label(end + 12, 68, "skb_end_pointer(A)")
  label(end + 12, 89, "skb_shinfo(A)")
  span(data, tail, 90, "skb_headlen(A)")

  // The shared info starts exactly at end.
  region(head, data, 112, 72, "headroom")
  region(data, tail, 112, 72, "linear data", data: true)
  region(tail, end, 112, 72, "tailroom")
  record(end, 112, limit - end, "", ("struct skb_shared_info", "nr_frags = 2",
    "frags[0]", "frags[1]", "frag_list"))

  // Each fragment describes one byte range inside a page.
  let page(y, a, b, index) = {
    let name = "frags[" + str(index) + "]"
    label(head, y - 40, "page", title: true)
    span(head, a, y - 17, "offset")
    span(a, b, y - 17, "len")
    region(head, a, y, 36, "")
    region(a, b, y, 36, name, data: true)
    region(b, end, y, 36, "")
  }
  page(253, 154, 402, 0)
  page(365, 251, 495, 1)
  ptr(663, 172, (686, 172), (686, 271), (end, 271))
  ptr(663, 196, (720, 196), (720, 383), (end, 383))

  // frag_list is a pointer to C; C.next links D into A's data.
  record(790, 293, 148, "struct sk_buff   C", ("len", "next"), role: "data")
  record(790, 395, 148, "struct sk_buff   D", ("next = NULL", "len"), role: "data")
  ptr(674, 220, (748, 220), (748, 305), (790, 305))
  ptr(851, 329, (963, 329), (963, 407), (938, 407))

  // Logical data order, independent of the underlying storage.
  label(head, 458, "skb_copy_bits(A, ...)", title: true)
  let parts = ((head, data, "linear data"), (data, 400, "frags[0]"),
    (400, 610, "frags[1]"), (610, 774, "C"), (774, limit, "D"))
  for (a, b, name) in parts {
    region(a, b, 480, 36, name, data: true)
  }
  span(head, data, 535, "skb_headlen(A)")
  span(data, limit, 535, "A->data_len")
  span(head, limit, 562, "A->len")
})
