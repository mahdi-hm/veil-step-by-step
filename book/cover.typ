// Cover for the Veil manual. Render: typst compile --format png --ppi 211 cover.typ cover.png
#let blue = rgb("#1D4E89")
#let teal = rgb("#00695C")
#let orange = rgb("#B34700")
#let purple = rgb("#5B2C83")
#set page(width: 6in, height: 8in, margin: 0pt, fill: rgb("#FBFAF6"))
#set text(font: "Avenir Next", fill: rgb("#111111"))

#place(top, rect(width: 100%, height: 3.3in, fill: blue))
#place(top + left, dx: 0.45in, dy: 0.55in, block(width: 5.1in)[
  #text(size: 15pt, fill: rgb("#F5C99B"), weight: "bold")[A SHORT, HANDS-ON GUIDE]
  #v(0.15in)
  #text(size: 40pt, fill: white, weight: "bold")[Veil, step by step]
  #v(0.05in)
  #text(size: 18pt, fill: white)[Model, check, and prove state machines in Lean 4]
])

// A small state graph: three states and one bad state.
#let st(x, y, label, c, dash: none) = place(top + left, dx: x, dy: y,
  box(width: 1.35in, height: 0.6in, radius: 8pt, fill: c.lighten(82%),
    stroke: (paint: c, thickness: 2.5pt, dash: dash),
    align(center + horizon, text(size: 14pt, weight: "bold", fill: c.darken(20%), label))))
#let arrow(x1, y1, x2, y2, c) = {
  place(top + left, line(start: (x1, y1), end: (x2, y2), stroke: 2.5pt + c))
}
#st(0.45in, 3.95in, "lock free", teal)
#st(2.33in, 3.95in, "c0 holds", blue)
#st(4.2in, 3.95in, "c1 holds", blue)
#st(2.33in, 5.2in, "both hold?", orange, dash: "dashed")
#arrow(1.8in, 4.25in, 2.33in, 4.25in, rgb("#222222"))
#arrow(3.68in, 4.25in, 4.2in, 4.25in, rgb("#222222"))
#arrow(3.0in, 4.55in, 3.0in, 5.2in, orange)
#place(top + left, dx: 3.12in, dy: 4.72in, text(size: 12pt, fill: orange, weight: "bold")[✗ never, proved])

#place(bottom + left, dx: 0.45in, dy: -0.55in, block(width: 5.1in)[
  #line(length: 100%, stroke: 2pt + purple)
  #v(0.08in)
  #text(size: 13pt)[For engineers who know a little Lean and want to model a real protocol before writing its code.]
  #v(0.08in)
  #text(size: 12pt, fill: purple, weight: "bold")[Veil commit 7277d7f · Lean 4.35.0 · November 2026]
])
