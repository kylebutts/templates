// CSS px are 1/96 inch in print. The builder's measure labels map to em widths.
#let measure-widths = (("60ch", 28), ("70ch", 33), ("80ch", 37), ("90ch", 42))

#let typeset(
  measure: "80ch",
  heading-font: "Public Sans",
  body-font: "Roboto Slab",
  mono-font: "JetBrains Mono",
  size: 18,
  leading: 1.6,
  flow: 2em,
  page-width: 8.5in,
  page-height: 11in,
  margin: 0.75in,
  foreground: rgb("#171717"),
  muted: rgb("#666666"),
  rule: rgb("#d4d4d4"),
  surface: rgb("#f3f3f3"),
  body,
) = {
  let base = if type(size) == length { size } else { size * 0.75pt }
  let gap = flow.em * base + flow.abs
  let width = if measure == auto {
    page-width - 2 * margin
  } else if type(measure) == length {
    measure.em * base + measure.abs
  } else {
    let preset = measure-widths.find(pair => pair.first() == measure)
    assert(preset != none, message: "Use 60ch, 70ch, 80ch, 90ch, auto, or a Typst length for measure.")
    preset.last() * base
  }
  let heading-family = if heading-font == auto { body-font } else { heading-font }

  set page(
    width: page-width,
    height: page-height,
    margin: (x: calc.max(margin, (page-width - width) / 2), y: margin),
  )
  set text(font: body-font, size: base, fill: foreground, top-edge: 0.8em, bottom-edge: -0.2em)
  // CSS leading is baseline to baseline. Typst's leading adds to the text edges.
  set par(leading: (leading - 1) * 1em, spacing: gap)
  set block(spacing: auto)

  show heading: it => {
    let index = calc.min(it.level, 6) - 1
    let scale = (1.75, 1.25, 1.125, 1, 0.875, 0.8125).at(index)
    let line-height = (1.3, 1.4, 1.45, 1.5, 1.5, 1.5).at(index)
    set text(
      font: heading-family,
      size: scale * base,
      weight: if index < 4 { 600 } else { 500 },
      fill: if index < 4 { foreground } else { muted },
      tracking: if index == 5 { 0.08em } else { 0em },
    )
    set par(leading: (line-height - 1) * 1em)
    set block(above: if index == 1 { 1.4 * gap } else { gap }, below: base, sticky: true)
    show link: set text(weight: if index < 4 { 600 } else { 500 })
    if index < 4 {
      show raw.where(block: false): set text(size: 0.9em / 0.85)
      it
    } else if index == 5 {
      upper(it)
    } else {
      it
    }
  }

  show strong: set strong(delta: 0)
  show strong: set text(weight: 600)
  show link: underline.with(stroke: 0.55pt + foreground.lighten(70%))
  show link: set text(weight: 500)
  show strike: set text(fill: muted)
  set highlight(fill: rgb("#f5e9b4"), radius: 0.2em, extent: 0.15em)

  set list(
    marker: ([•], [◦], [▪]).map(symbol => text(fill: muted, symbol)),
    indent: 0.8em,
    body-indent: 0.4em,
    spacing: 0.5em,
  )
  set enum(
    numbering: n => text(fill: muted, str(n) + "."),
    indent: 0.35em,
    body-indent: 0.4em,
    spacing: 0.5em,
  )
  show list: set par(spacing: 0.5em)
  show enum: set par(spacing: 0.5em)
  show terms: set par(spacing: 0.25em)
  show terms: set block(above: gap, below: gap)
  set terms(indent: 1em, hanging-indent: 0pt, spacing: 1em, separator: linebreak())

  set raw(tab-size: 2)
  show raw.where(block: false): it => box(
    fill: surface,
    radius: 0.26em,
    inset: (x: 0.255em),
    outset: (y: 0.1em),
    text(size: 0.85em, it),
  )
  // Typst's raw text applies its own 0.8em scale. Restore 1em before
  // applying the CSS scales, and keep literal code characters distinct.
  show raw: set text(font: mono-font, size: 1.25em, ligatures: false, features: (calt: 0))
  show raw.where(block: true): it => block(
    width: 100%,
    fill: surface,
    radius: 0.5em,
    inset: (x: 0.875em, y: 0.65625em),
    above: gap,
    below: gap,
    breakable: false,
    {
      set text(size: 0.875em, dir: ltr)
      set par(leading: 0.5em, spacing: 0.5em)
      it
    },
  )

  // Draw the rule on one wrapper. A native quote can contain several blocks.
  show quote.where(block: true): it => block(
    width: 100%,
    above: gap,
    below: gap,
    stroke: (left: 1.5pt + rule),
    breakable: false,
    {
      set block(above: 0pt, below: 0pt)
      set pad(left: 1em, right: 0pt)
      it
    },
  )
  show divider: set line(stroke: 0.75pt + rule)
  show divider: set block(above: 2.4 * gap, below: gap, sticky: true)
  show math.equation.where(block: true): set block(spacing: gap, inset: (y: 0.25em))

  show figure: set block(spacing: gap, breakable: false)
  set figure(numbering: none)
  set figure(gap: 0.75em)
  show figure.caption: set text(size: 0.875em, fill: muted)
  show figure: it => {
    show image: picture => block(radius: 0.5em, clip: true, spacing: 0pt, picture)
    it
  }

  // Cell borders preserve real Typst tables, including headers and alignment.
  set table(
    align: start + top,
    stroke: (_, y) => if y == 0 { none } else { (top: 0.75pt + rule) },
    inset: (x, _) => (left: if x == 0 { 0pt } else { 1em }, right: 1em, y: 0.75em),
  )
  show table: set text(number-width: "tabular")
  show table: set par(leading: 0.5em)
  show table: set block(spacing: gap, stroke: (bottom: 0.75pt + rule))

  set footnote.entry(separator: line(length: 100%, stroke: 0.75pt + rule), clearance: gap)
  show footnote.entry: set text(size: 0.875em, fill: muted)

  // Roboto Slab has no italic face. Give emphasis an italic face in print.
  if body-font == "Roboto Slab" {
    show emph: set text(font: "Libertinus Serif")
    body
  } else {
    body
  }
}

// Static checkbox markers have a hanging indent and work without a symbol font.
#let tasks(..items) = list(
  marker: none,
  indent: 0.25em,
  body-indent: 0pt,
  ..items.pos().map(((checked, body)) => grid(
    columns: (0.85em, 1fr),
    column-gutter: 0.5em,
    box(
      width: 0.85em,
      height: 0.85em,
      radius: 0.12em,
      stroke: 0.65pt + luma(90),
      fill: if checked { luma(35) } else { none },
      if checked {
        place(dx: 0.17em, dy: 0.22em, line(
          start: (0pt, 0.17em),
          end: (0.14em, 0.31em),
          stroke: 0.85pt + white,
        ))
        place(dx: 0.17em, dy: 0.22em, line(
          start: (0.14em, 0.31em),
          end: (0.5em, 0pt),
          stroke: 0.85pt + white,
        ))
      },
    ),
    body,
  )),
)

#let kbd(body) = box(
  stroke: (rest: 0.75pt + rgb("#d4d4d4"), bottom: 1.5pt + rgb("#d4d4d4")),
  radius: 0.3em,
  inset: (x: 0.3em, y: 0.05em),
  text(size: 0.85em, weight: 500, body),
)
