// Print palette and type hierarchy from theme.scss.
#let ink = rgb("#172034")
#let muted = rgb("#544f68")
#let accent = rgb("#51419f")
#let panel = rgb("#f8fafc")
#let rule = rgb("#d3dce7")
#let frame = rgb("#8ea0b5")
#let frame-width = 0.65pt
#let frame-stroke = frame-width + frame
#let panel-header = color.mix((accent, 6%), (panel, 94%), space: rgb)
#let prose = "Source Sans 3"
#let mono = "JetBrains Mono"

#let hairline = line(length: 100%, stroke: 0.6pt + rule)
// Keep filled captions and code blocks clear of the outer stroke.
#let framed-panel = block.with(
  width: 100%, fill: panel, stroke: frame-stroke, inset: frame-width / 2,
)

#let book-chapter-meta(body) = block(
  above: 0pt, below: 8pt, sticky: true, text(size: 12pt, fill: muted, body),
)
#let panel-title(body, size: 11pt, padding: 4pt) = block(
  width: 100%, above: 0pt, below: 0pt, inset: (x: 6pt, y: padding),
  fill: panel-header, stroke: (bottom: frame-stroke),
  align(left, text(size: size, body)),
)

#let part-supplement = [Part]
#let book-part-depth = state("minimal-part-depth", 0)
#let book-part(depth: 0, body) = {
  pagebreak(weak: true)
  book-part-depth.update(depth)
  heading(level: 1, numbering: none, supplement: part-supplement, body)
  pagebreak(weak: true)
}
#let book-chapter(body) = {
  pagebreak(weak: true)
  show heading.where(level: 1): it => block(width: 100%, above: 0pt, below: 19pt, sticky: true, {
    if it.numbering != none {
      block(above: 0pt, below: 8pt, text(
        font: mono, size: 13pt, weight: "medium", fill: accent,
        counter(heading).display(it.numbering),
      ))
    }
    block(above: 0pt, width: 100%, text(
      font: mono, size: 25pt, weight: "semibold", tracking: -0.5pt, it.body,
    ))
  })
  body
}

#let book-callout(
  body: [], title: [], marker: none, simple: false, transparent: false,
  background_color: none, icon_color: none, icon: none, body_background_color: none,
) = {
  // Quarto's cross-reference rule replaces the text inside these two title blocks.
  let label = [#if marker != none [#text(font: mono, fill: accent, marker) ]#title]
  let header = block(below: 0pt, block(
    width: 100%, fill: if simple { none } else { panel-header },
    stroke: if simple { none } else { (bottom: frame-stroke) },
    inset: if simple { (x: 9pt, top: 6pt) } else { (x: 6pt, y: 4pt) },
    label,
  ))
  framed-panel(
    fill: if transparent { none } else { panel },
    breakable: false,
    header + block(width: 100%, inset: (x: 9pt, y: 6pt), text(size: 12pt, weight: "regular", body)),
  )
}

#let inside-cell = state("minimal-inside-cell", false)
#let book-cell-source(body) = block(width: 100%, above: 0pt, below: 0pt, {
  body
  // Give the divider its own height so the next panel's fill cannot cover it.
  block(width: 100%, height: frame-width, above: 0pt, below: 0pt, fill: frame)
})
#let book-cell(body) = {
  inside-cell.update(true)
  show raw.where(block: true): set block(stroke: none, above: 0pt, below: 0pt)
  framed-panel(body)
  inside-cell.update(false)
}
#let book-panel(body) = context {
  if inside-cell.get() {
    body
  } else {
    framed-panel(body)
  }
}
#let book-video(title, body) = framed-panel(
  breakable: false,
  panel-title(
    text(font: mono, weight: "semibold", [#text(fill: accent)[\[◉°\]] #title]),
    size: 9pt,
  )
    + block(inset: (x: 9pt, y: 8pt), text(size: 9pt, body)),
)

#let book-numbering(..numbers) = {
  let values = numbers.pos()
  if values.len() != 1 {
    return numbering(chapter-pattern("1.1", "A.1"), ..values)
  }
  let num = values.first()
  let tag = if in-appendix.get() {
    numbering("A", num)
  } else {
    let digits = str(num)
    if digits.len() < 2 { "0" + digits } else { digits }
  }
  "[" + tag + "]"
}

#let minimal-book(
  title: [], subtitle: [], authors: (), date: [], lang: "en", region: none,
  toc: true, toc-title: [], toc-depth: 2, lof: none, lot: none, doc,
) = {
  set document(title: title, author: authors.map(author => content-to-string(author)))
  set text(font: prose, size: 11pt, fill: ink, lang: lang, region: region)
  set par(leading: 0.64em, spacing: 0.88em, justify: false)
  set heading(numbering: book-numbering)
  show link: set text(fill: accent)
  show link: underline
  show ref: set text(fill: accent)
  show cite: set text(fill: accent)
  show footnote.entry: set text(size: 8.5pt)
  show bibliography: set text(size: 10pt)
  show quote.where(block: true): it => block(
    width: 100%, inset: (left: 11pt), stroke: (left: 2pt + accent), it.body,
  )
  set bibliography(title: none)

  show heading: set text(font: mono, weight: "bold")
  show heading.where(level: 1): set text(size: 23pt, weight: "semibold", tracking: -0.6pt)
  show heading.where(level: 2): set text(size: 15pt, tracking: -0.32pt)
  show heading.where(level: 3): set text(size: 12pt, tracking: -0.15pt)
  show heading.where(level: 4): set text(size: 10pt)
  show heading: it => {
    let title-line = context {
      if it.numbering != none {
        text(fill: accent, weight: "medium", counter(heading).display(it.numbering))
        h(0.55em)
      }
      it.body
    }
    if it.level == 1 and it.supplement == part-supplement {
      v(28%)
      align(center, text(size: 21pt, fill: accent, it.body))
    } else if it.level == 1 {
      pagebreak(weak: true)
      block(above: 0pt, below: 14pt, sticky: true, stack(spacing: 4pt, title-line, hairline))
    } else if it.level == 2 {
      block(above: 22pt, below: 17pt, sticky: true, stack(spacing: 4pt, title-line, hairline))
    } else {
      block(above: 22pt, below: 14pt, sticky: true, title-line)
    }
  }

  show raw: set text(font: mono)
  show raw.where(block: false): it => box(fill: panel, inset: (x: 2pt), text(size: 0.9em, fill: accent, it))
  show raw.where(block: true): set block(
    fill: panel, stroke: frame-stroke, width: 100%, inset: (x: 8pt, y: 7pt), radius: 0pt,
  )
  show raw.where(block: true): set text(size: 10pt)
  show raw.where(block: true): it => {
    set block(breakable: false) if it.text.split("\n").len() <= 12
    it
  }
  show math.equation.where(block: true): it => block(
    width: 100%, fill: panel, inset: (x: 7pt, y: 5pt), align(center, it),
  )

  let table-rules = (top: none, right: none, bottom: frame-stroke, left: none)
  set table(fill: panel, stroke: table-rules, inset: (x: 6pt, y: 4pt))
  show table: set text(size: 12pt)
  show table: set table(stroke: table-rules)
  show table.hline: set table.hline(stroke: frame-stroke)
  show table.header: set text(weight: "bold")
  set figure(placement: none, gap: 0pt)
  show figure.caption: it => {
    let is-figure-or-table = it.kind in ("quarto-float-fig", "quarto-float-tbl", image, table)
    panel-title(
      size: if is-figure-or-table { 12pt } else { 11pt },
      padding: if is-figure-or-table { 8pt } else { 4pt },
      {
        if it.numbering != none and it.supplement != none {
          strong([#it.supplement #it.counter.display(it.numbering)#it.separator])
        }
        it.body
      },
    )
  }
  let images = figure.where(kind: "quarto-float-fig")
  let tables = figure.where(kind: "quarto-float-tbl")
  let listings = figure.where(kind: "quarto-float-lst")
  show images.or(tables).or(listings): set figure(numbering: book-float-numbering)
  show images: it => {
    show image: img => pad(x: 9pt, y: 8pt, img)
    book-panel(it)
  }
  show tables: it => {
    show table: tbl => pad(x: 9pt, y: 8pt, tbl)
    book-panel(it)
  }
  show listings: it => {
    show raw.where(block: true): set block(stroke: none)
    context {
      if inside-cell.get() { book-cell-source(it) } else { framed-panel(it) }
    }
  }

  // The compact layout and alternating folios follow the Books.jl reference.
  if title != [] {
    page(numbering: none, footer: none, align(center, {
      set text(font: "Libertinus Serif", fill: black)
      v(8%)
      block(below: 0pt, {
        set par(leading: 0.36em)
        text(size: 36pt, title)
      })
      if subtitle != [] { block(above: 12pt, below: 0pt, text(size: 19pt, subtitle)) }
      if authors.len() > 0 or date != [] {
        block(above: 42pt, {
          if authors.len() > 0 { block(text(size: 18pt, style: "italic", authors.join([, ]))) }
          if date != [] { block(text(size: 11pt, date)) }
        })
      }
    }))
  }

  set page(footer: context {
    let num = counter(page).get().first()
    align(if calc.even(num) { left } else { right }, text(font: mono, size: 8pt, fill: muted, str(num)))
  })
  counter(page).update(1)

  set outline(indent: 1em)
  show outline.entry: set text(font: mono, size: 9pt)
  show outline.entry.where(level: 1): set text(weight: "semibold")
  if toc {
    show outline.entry: set text(size: 11pt)
    show outline.entry: it => context {
      let loc = it.element.location()
      let depth = book-part-depth.at(loc)
      let entry = if it.element.supplement == part-supplement {
        block(above: 0.9em, below: 0.25em, text(fill: accent, it))
      } else {
        it
      }
      pad(left: depth * 1.25em, y: 2pt, entry)
    }
    outline(title: if toc-title == [] { auto } else { toc-title }, depth: toc-depth)
  }
  if lof != none { outline(title: lof, target: images) }
  if lot != none { outline(title: lot, target: tables) }
  if toc or lof != none or lot != none { pagebreak(weak: true) }

  set text(size: 13pt)
  set par(leading: 0.78em, spacing: 1.06em)
  show selector(list).or(enum): it => it + v(4pt)
  doc
}
