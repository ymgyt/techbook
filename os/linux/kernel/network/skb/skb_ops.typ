#import "/lib/diagram.typ": diagram, ptr, label, stroke, colors, draw
#import draw: rect, content

// typst watch --root "$(git rev-parse --show-toplevel)" skb_ops.typ skb_ops.svg
// net/core/skbuff.c: __skb_clone, __pskb_copy_fclone, skb_copy.
// One ordinary page fragment, no frag_list. Positions are schematic.
#diagram({
  let center(x, y, name) = content((x, -y), anchor: "center", name)
  let block(a, b, y, h, name, data: false) = {
    rect((a, -y), (b, -y - h), stroke: stroke, fill: if data { colors.data } else { white })
    center((a + b) / 2, y + h / 2, name)
  }
  let head = 40
  let hdr = 174
  let last = 298
  let end = 406
  let right = 602
  let page = 704
  let height = 44
  let linear-tail = 440
  let linear-end = 548

  // Pointers above and below a buffer share its horizontal coordinates.
  let view(y, name, above: true, payload-only: false, linear: false) = {
    let sign = if above { 1 } else { -1 }
    let edge = y + sign * 12
    block(0, if linear { linear-end + right - end } else { right }, y - 12, 24, "", data: true)
    for (x, field) in ((head, "head"), (if payload-only { last } else { hdr },
      if payload-only { "data = tail" } else { "data" }),
      (if linear { linear-end } else { end }, "end")) {
      center(x, y, field)
      ptr(x, edge, (x, edge + sign * 33))
    }
    if not payload-only {
      let tail = if linear { linear-tail } else { last }
      center(tail, y, "tail")
      ptr(tail, edge, (tail, edge + sign * 33))
    }
    label(0, y - sign * 26, name, title: true)
  }

  let buffer(y, linear: false) = {
    block(head, hdr, y, height, "headroom")
    block(hdr, last, y, height, "TCP header", data: true)
    if linear {
      block(last, linear-tail, y, height, "payload", data: true)
      block(linear-tail, linear-end, y, height, "tailroom")
      block(linear-end, linear-end + right - end, y, height, "")
      center(linear-end + (right - end) / 2, y + 12, "skb_shared_info")
      center(linear-end + (right - end) / 2, y + 32, "nr_frags = 0")
    } else {
      block(last, end, y, height, "tailroom")
      block(end, right, y, height, "")
      center((end + right) / 2, y + 12, "skb_shared_info")
      center((end + right) / 2, y + 32, "frags[0]")
    }
  }
  let fragment(y) = {
    label(page, y - 13, "page", title: true)
    block(page, page + 36, y, height, "")
    block(page + 36, page + 182, y, height, "payload", data: true)
    block(page + 182, page + 216, y, height, "")
  }

  // TCP retains the original payload-only skb. The sole header writer
  // has already prepended a TCP header in the shared headroom.
  label(0, 0, "skb_clone()", title: true)
  label(178, 0, "after the clone prepends the TCP header")
  view(61, "original   struct sk_buff    nohdr = 1", payload-only: true)
  buffer(106)
  fragment(106)
  ptr(569, 138, (page, 138))
  view(195, "clone      struct sk_buff    nohdr = 0", above: false)

  // Both copy examples start with a linear header and a page-backed payload.
  let copies(top, full: false) = {
    let y = top + 106
    let bottom = y + 84
    label(0, top, if full { "skb_copy()" } else { "pskb_copy()" }, title: true)
    view(y - 45, "original   struct sk_buff")
    buffer(y)
    buffer(bottom, linear: full)
    view(bottom + height + 45, "copy       struct sk_buff", above: false, linear: full)
    if full {
      fragment(y)
      ptr(569, y + 32, (page, y + 32))
    } else {
      fragment(y + 42)
      ptr(569, y + 32, (657, y + 32), (657, y + 53), (page, y + 53))
      ptr(569, bottom + 32, (657, bottom + 32), (657, y + 75), (page, y + 75))
    }
  }
  copies(275)
  copies(640, full: true)
})
