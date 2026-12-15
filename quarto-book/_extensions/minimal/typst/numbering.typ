#let in-appendix = state("minimal-appendix", false)
#let chapter-pattern(normal, appendix) = {
  if in-appendix.get() { appendix } else { normal }
}
#let equation-numbering(n) = numbering(
  chapter-pattern("(1.1)", "(A.1)"), counter(heading).get().first(), n,
)
#let callout-numbering(n) = numbering(
  chapter-pattern("1.1", "A.1"), counter(heading).get().first(), n,
)
#let book-float-numbering(n) = {
  let chapter = counter(heading).get().first()
  if chapter == 0 { str(n) } else { numbering(chapter-pattern("1.1", "A.1"), chapter, n) }
}
#let subfloat-numbering(parent, child) = numbering(
  chapter-pattern("1.1a", "A.1a"), counter(heading).get().first(), parent, child,
)
#let theorem-inherited-levels = 1
#let theorem-numbering(loc) = if in-appendix.at(loc) { "A.1" } else { "1.1" }
#let theorem-render(prefix: none, title: "", full-title: auto, body) = block(
  inset: (left: 9pt),
  stroke: (left: 2pt + rgb("#51419f")),
  {
    if full-title not in ("", auto, none) { strong(full-title); linebreak() }
    body
  },
)
