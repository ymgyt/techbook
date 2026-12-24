#import "/lib/diagram.typ": diagram, label, ptr, stroke, colors, draw
#import draw: rect, line, content

// typst watch --root "$(git rev-parse --show-toplevel)" skb_buffer_ops.typ skb_buffer_ops.svg
// include/linux/skbuff.h: skb_reserve, __skb_put, __skb_push, __skb_pull.
// One linear skb. Each output is the next input. Positions are schematic.
// R = reserved headroom, P1 and P2 = payload lengths, H = header length (H <= R).
#diagram({
  let head = 236
  let header = 364
  let payload = 502
  let split = 658
  let last = 814
  let end = 942
  let height = 36
  let pitch = 155
  let center(x, y, s) = content((x, -y), anchor: "center", s)
  let region(a, b, y, name, active: false) = {
    if b > a {
      rect((a, -y), (b, -y - height), stroke: stroke, fill: if active { colors.data } else { white })
      center((a + b) / 2, y + height / 2, name)
    }
  }
  let span(a, b, y, name) = {
    let mid = (a + b) / 2
    let gap = name.len() * 3.9 + 8
    for (x, stop) in ((a, mid - gap), (b, mid + gap)) {
      line((x, -y + 5), (x, -y - 5), stroke: stroke)
      line((x, -y), (stop, -y), stroke: stroke)
    }
    center(mid, y, name)
  }
  let state(i, data, tail, length, old-tail: none) = {
    let y = i * pitch
    let marker(x, name) = {
      center(x, y - 32, name)
      ptr(x, y - 19, (x, y))
    }
    if data == head {
      marker(head, "head = data = tail")
    } else {
      marker(head, "head")
      marker(data, if data == tail { "data = tail" } else if data == old-tail { "data = dst (old tail)" } else { "data" })
      if tail != data { marker(tail, "tail") }
    }
    marker(end, "end")
    if old-tail != none and old-tail != data { marker(old-tail, "dst = old tail") }
    region(head, data, y, if data == header { "headroom (R-H)" } else { "headroom (R)" })
    if data < tail {
      region(data, payload, y, "header (H)", active: true)
      region(payload, split, y, "payload (P1)", active: true)
      region(split, tail, y, "payload (P2)", active: true)
      span(data, tail, y + height + 18, "skb->len = " + length)
    } else {
      center(data, y + height + 18, "skb->len = " + length)
    }
    region(tail, end, y, "tailroom")
  }
  let move(i, call, field, a, b) = {
    let y = i * pitch + 87
    label(0, y, call, title: true)
    ptr(a, y, (b, y))
    center((a + b) / 2, y - 13, field)
  }

  label(0, 9, "linear skb", title: true)
  label(0, 29, "skb->data_len = 0")
  state(0, head, head, "0")
  move(0, "skb_reserve(skb, R)", "data, tail", head, payload)
  state(1, payload, payload, "0")
  move(1, "dst = skb_put(skb, P1)", "tail", payload, split)
  state(2, payload, split, "P1", old-tail: payload)
  move(2, "dst = skb_put(skb, P2)", "tail", split, last)
  state(3, payload, last, "P1 + P2", old-tail: split)
  move(3, "skb_push(skb, H)", "data", payload, header)
  state(4, header, last, "H + P1 + P2")
  move(4, "skb_pull(skb, H)", "data", header, payload)
  state(5, payload, last, "P1 + P2")
})
