# Latex templates

This is a repository of all my latex templates. I've done my best to document every line of code for these themes so that you can understand what it does and delete/modify things as you see fit. You can see a live preview of each one here:

[Slides](https://raw.githack.com/kylebutts/latex-templates/main/latex-slides/slides.pdf) | 
[Article](https://raw.githack.com/kylebutts/latex-templates/main/latex-article/article.pdf) | 
[Referee Report](https://raw.githack.com/kylebutts/latex-templates/main/referee-response/responses.pdf) |
[Quarto Book (HTML)](https://raw.githack.com/kylebutts/templates/main/quarto-book/_book/index.html) |
[Quarto Book (PDF)](https://raw.githack.com/kylebutts/templates/main/quarto-book/_book/Minimal-Template.pdf)


## Latex Slides 

<!-- latex-slides -->
[<img src="thumbnails/latex-slides-1.png" style="width: 100.0%" />](thumbnails/latex-slides-1.png)
[<img src="thumbnails/latex-slides-2.png" style="width: 100.0%" />](thumbnails/latex-slides-2.png)
[<img src="thumbnails/latex-slides-3.png" style="width: 100.0%" />](thumbnails/latex-slides-3.png)
<!-- latex-slides -->

This latex slide aims for nice typography, minimal aesthetics so the focus is on the content, and a set of helpful commands including easily colored words, full-size image frames, table highlighting, multi-column layouts, and more. The theme is highly customizable with (1) a well commented `slides.sty` file so you can tweak it and make it your own and (2) by defining the colors in the top of your document:

```latex
% Define `accent`/`accent2` colors for theme customization
\definecolor{accent}{HTML}{006896}
\definecolor{accent2}{HTML}{E64173}
\usepackage{slides}
```


## Latex Article

<!-- latex-article -->
[<img src="thumbnails/latex-article-1.png" style="width: 100.0%" />](thumbnails/latex-article-1.png)
[<img src="thumbnails/latex-article-2.png" style="width: 100.0%" />](thumbnails/latex-article-2.png)
<!-- latex-article -->



This is how I write my papers. There's not many special bells and whistles, but I think it looks nice and clean. 

### Math commands

I have a set of math commands in `math.sty` that borrow heavily from [Pascal Michaillat](https://github.com/pmichaillat/latex-math). See the document for examples of what I've included.

### Easily-hideable comments in paper

This also includes a very useful way to leave notes in a document. Then, you can comment `\kyle{Thoughts here}` to leave a comment. Toggling `\booltrue` to `\boolfalse` will hide the comments from the document.

```tex
% Conditionally display thoughts (hide by switching to `\boolfalse`)
\booltrue{INCLUDECOMMENTS}
\newcommand{\kyle}[1]{\coauthorComment[Kyle]{#1}}
```

#### Use `biblatex` instead of `natbib`

In paper.sty, replace
```tex
\usepackage{natbib}
\bibliographystyle{econ-aea}
```
with 
```tex
\usepackage[
  style = chicago-authordate,
  doi = true, 
  backend = biber,
  natbib = true
]{biblatex}
\usepackage[authordate, backend = biber]{biblatex-chicago}
```

2. Add the following 

In the main document, do the following: 
1. Add `\addbibresource{references.bib}` before `\begin{document}`
2. Replace `\bibliography{references.bib}` with ` `



## Response to Referees

<!-- referee-response -->
[<img src="thumbnails/referee-response-1.png" style="width: 100.0%" />](thumbnails/referee-response-1.png)
<!-- referee-response -->

The goal of this is to make referee reports look nice and make it easy to structure the document. For each referee, use this to create a section with the referee:

```tex
\NewRef{Referee 1}{R1}
```

Then for each comment, wrap the referee's comment with a `refcomment` environment and it will create a subsection and automatically number the comments
```tex
\begin{refcomment}

\end{refcomment}
```


## Quarto Book

[View the website](https://raw.githack.com/kylebutts/templates/main/quarto-book/_book/index.html) | [View the PDF](https://raw.githack.com/kylebutts/templates/main/quarto-book/_book/Minimal-Template.pdf)

### HTML preview

<!-- quarto-book-html -->
[<img src="thumbnails/quarto-book-html-1.png" alt="Quarto book website: typography and navigation" style="width: 100.0%" />](thumbnails/quarto-book-html-1.png)
[<img src="thumbnails/quarto-book-html-2.png" alt="Quarto book website: figure and table" style="width: 100.0%" />](thumbnails/quarto-book-html-2.png)
<!-- quarto-book-html -->

### PDF preview

<!-- quarto-book-pdf -->
[<img src="thumbnails/quarto-book-pdf-1.png" alt="Quarto book PDF: typography and prose" style="width: 100.0%" />](thumbnails/quarto-book-pdf-1.png)
[<img src="thumbnails/quarto-book-pdf-2.png" alt="Quarto book PDF: callout, code, and figure" style="width: 100.0%" />](thumbnails/quarto-book-pdf-2.png)
<!-- quarto-book-pdf -->

### Build

Run `quarto render` from `quarto-book/` to build the website and its downloadable Typst PDF. Use `quarto render --to minimal-typst` for the PDF alone. The built files in `quarto-book/_book/` are checked in so the raw.githack preview links work; include the updated output when publishing template changes.

The [Typst styles](quarto-book/_extensions/minimal/typst/typst-template.typ) follow the palette and typography in [theme.scss](quarto-book/theme.scss). The PDF uses U.S. Letter and takes its alternating page numbers from the [Books.jl Typst template](https://github.com/JuliaBooks/Books.jl/blob/main/defaults/template.typ).

The [video example](quarto-book/template-design.qmd) uses Quarto’s video player in HTML and a linked local preview in Typst. The preview is cropped from the [YouTube thumbnail](https://i.ytimg.com/vi/wo9vZccmqwc/sddefault.jpg).

## .gitignore

This is a recommended set of files to include in `.gitignore` to not commit ugly latex auxiliary files:

```text
*.aux
*.lof
*.log
*.lot
*.fls
*.out
*.toc
*.fmt
*.fot
*.cb
*.cb2
.*.lb
*.bbl
*.bbl-SAVE-ERROR
*.bcf
*.blg
*.fdb_latexmk
*.run.xml
*.synctex.gz
*.nav
*.snm
*.listing
*.vrb
```
