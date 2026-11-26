// Typst template for the Veil manual.
// Default: 6 x 8 in pages for a 7-inch color e-ink screen. With -V desktop=true: US Letter.
// Palette: strong, saturated, not neon; all text dark on light.
#let ink = rgb("#111111")
#let blue = rgb("#1D4E89")
#let teal = rgb("#00695C")
#let orange = rgb("#B34700")
#let purple = rgb("#5B2C83")
#let codebg = rgb("#F4F1EA")
#let desktop = $if(desktop)$true$else$false$endif$
// Font sizes: Kindle values, or desktop values for the same roles.
#let sz = if desktop {
  (body: 11pt, code: 9.5pt, icode: 9.5pt, foot: 9pt, chap: 11pt, h1: 20pt, h2: 14pt, h3: 12pt, table: 10pt, caption: 9.5pt, toc: 20pt)
} else {
  (body: 13pt, code: 10.2pt, icode: 11pt, foot: 10pt, chap: 13pt, h1: 23pt, h2: 16pt, h3: 14pt, table: 11.5pt, caption: 11pt, toc: 22pt)
}

#let callout(kind, title, body) = {
  let (fg, bg) = if kind == "tip" { (teal, rgb("#E3F3EF")) }
    else if kind == "warning" { (orange, rgb("#FCEBDD")) }
    else if kind == "key" { (blue, rgb("#E2ECF7")) }
    else { (purple, rgb("#EFE6F7")) }
  block(width: 100%, fill: bg, stroke: (left: 4pt + fg), inset: (x: 9pt, y: 8pt), radius: (right: 3pt),
    // Desktop: callouts are short, so keep each one whole (no title alone at a page end).
    breakable: not desktop, above: 1em, below: 1em)[
    #text(fill: fg, weight: "bold", font: "Avenir Next")[#title]
    #v(-0.3em)
    #body
  ]
}

$if(highlighting-definitions)$
$highlighting-definitions$
$endif$

// Code blocks: one shaded box, lines kept, long lines wrap.
#let Skylighting(fill: none, number: false, start: 1, sourcelines) = {
  let blocks = []
  for (i, ln) in sourcelines.enumerate() { if i > 0 { blocks = blocks + linebreak() }; blocks = blocks + ln }
  block(width: 100%, fill: codebg, inset: (x: 6pt, y: 6pt), radius: 2pt, stroke: (left: 2.5pt + blue),
    breakable: sourcelines.len() > 16, above: 0.7em, below: 0.8em, { set par(leading: 0.42em, justify: false); blocks })
}
// Inline code, called by the Lua filter.
#let icode(s) = box(fill: codebg, inset: (x: 2pt), outset: (y: 2.5pt), radius: 2pt, text(size: sz.icode, raw(s)))

#set document(title: "$title$", author: "$author$")
#set page(..if desktop { (paper: "us-letter", margin: (x: 1in, y: 1in)) }
    else { (width: 6in, height: 8in, margin: (x: 0.32in, top: 0.42in, bottom: 0.5in)) },
  footer: context {
    let n = counter(page).get().first()
    if n > 2 { align(center, text(size: sz.foot, fill: ink, font: "Avenir Next")[#n]) }
  })
#set text(font: "Charter", size: sz.body, fill: ink, lang: "en", hyphenate: true)
#set par(justify: false, leading: 0.6em, spacing: 0.95em)
#set list(indent: 0.4em, spacing: 0.6em)
#set enum(indent: 0.4em, spacing: 0.6em)

#show link: it => text(fill: blue, underline(it))

#set heading(numbering: (..n) => if n.pos().len() <= 2 { numbering("1.1", ..n) })
#show heading: set text(font: "Avenir Next", fill: blue, hyphenate: false)
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(0.2em)
  block(below: 0.9em)[
    #if it.numbering != none {
      text(size: sz.chap, fill: orange, weight: "bold")[CHAPTER #counter(heading).display("1")]
      linebreak()
    }
    #text(size: sz.h1, weight: "bold")[#it.body]
    #v(-0.4em)
    #line(length: 100%, stroke: 2pt + blue)
  ]
}
#show heading.where(level: 2): it => block(above: 1.2em, below: 0.6em, text(size: sz.h2, weight: "bold", it))
#show heading.where(level: 3): it => block(above: 1em, below: 0.5em, text(size: sz.h3, weight: "bold", fill: teal, it.body))

#show raw: set text(font: "DejaVu Sans Mono", size: sz.code)

#set table(stroke: 0.8pt + rgb("#555555"), inset: 5pt)
#show table.cell: set align(left)
#show table.cell: set par(justify: false)
#show figure.where(kind: table): set block(breakable: true)
#show table.cell.where(y: 0): set text(weight: "bold", fill: blue)
#show table: set text(size: sz.table)

#show figure: set block(breakable: false) if not desktop
// Desktop: keep pictures whole, but let long tables flow across pages.
#show figure.where(kind: image): set block(breakable: false) if desktop
#show figure.caption: set text(size: sz.caption, style: "italic")
#set image(fit: "contain")

// Cover page
#if desktop {
  // The cover is a 6 x 8 in picture; center it on the Letter page.
  page(margin: 0pt, footer: none, fill: rgb("#E9E6DF"),
    align(center + horizon, box(stroke: 0.5pt + rgb("#999999"), image("$cover-image$", width: 6.2in))))
} else {
  page(margin: 0pt, footer: none)[#image("$cover-image$", width: 100%, height: 100%)]
}

$for(include-before)$
$include-before$
$endfor$

$if(toc)$
#page[
  #text(font: "Avenir Next", size: sz.toc, weight: "bold", fill: blue)[Contents]
  #v(0.4em)
  #show outline.entry.where(level: 1): set text(weight: "bold")
  #outline(title: none, depth: 1, indent: 1em)
]
$endif$

$body$
