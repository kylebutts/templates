#show: doc => minimal-book(
  title: [$title$],
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(by-author)$
  authors: ($for(by-author)$[$it.name.literal$],$endfor$),
$endif$
$if(date)$
  date: [$date$],
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
$if(region)$
  region: "$region$",
$endif$
$if(toc)$
  toc: $toc$,
$endif$
  toc-title: [$if(toc-title)$$toc-title$$else$$labels.table-of-contents$$endif$],
  toc-depth: $toc-depth$,
$if(lof)$
  lof: [$if(crossref.lof-title)$$crossref.lof-title$$else$$quarto.language.crossref-lof-title$$endif$],
$endif$
$if(lot)$
  lot: [$if(crossref.lot-title)$$crossref.lot-title$$else$$quarto.language.crossref-lot-title$$endif$],
$endif$
  doc,
)
