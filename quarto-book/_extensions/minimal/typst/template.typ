$numbering.typ()$
$definitions.typ()$
$typst-template.typ()$

$for(header-includes)$
$header-includes$
$endfor$

// The Lua filter places this at the book's references div when one is present.
#let book-references = [
$biblio.typ()$
]

$page.typ()$
$typst-show.typ()$

$for(include-before)$
$include-before$
$endfor$

$body$
$notes.typ()$

$if(minimal-refs)$$else$
#book-references
$endif$

$for(include-after)$
$include-after$
$endfor$
