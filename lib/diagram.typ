#import "@preview/cetz:0.5.3": canvas, draw
#import draw: content, circle, line, rect

// Coordinates in points, x right and y down.
#let row = 24
#let body-weight = 300
#let stroke = 0.75pt

#let diagram(elements) = {
  set page(width: auto, height: auto, margin: 12pt, fill: white)
  set text(font: ("JetBrainsMono NF", "DejaVu Sans Mono"), weight: body-weight, size: 13pt)
  canvas(length: 1pt, elements)
}

#let label(x, y, s, title: false) = {
  content((x, -y), anchor: "west",
    text(weight: if title { 500 } else { body-weight }, s))
}

#let ptr(x, y, ..points) = {
  circle((x, -y), radius: 1.8, fill: black, stroke: none)
  line((x, -y), ..points.pos().map(p => (p.first(), -p.last())),
    stroke: stroke, mark: (end: ">", length: 6pt))
}

#let record(x, y, w, kind, fields, role: none) = {
  let colors = (ops: rgb("#dcfce7"), data: rgb("#fef3c7"))
  let fill = if role == none { white } else { colors.at(role) }
  label(x, y - 13, kind, title: true)
  rect((x, -y), (x + w, -y - row * fields.len()), fill: fill, stroke: stroke)
  for (i, field) in fields.enumerate() {
    let top = y + row * i
    if i > 0 {
      line((x, -top), (x + w, -top), stroke: 0.45pt)
    }
    label(x + 9, top + row / 2, field)
  }
}
