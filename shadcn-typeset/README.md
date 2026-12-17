# shadcn Typeset for Typst

A Typst template based on the shadcn Typeset stylesheet. [The demo PDF](demo.pdf) shows all five builder examples. Docs, Chat, Article, Changelog, and Notes each start on a new page. Edit the options at the top of `demo.typ` to try another setting across all five.

## Build the demo

Run this from the repository root with Typst 0.15 or newer. The fonts and article images are included, so the demo builds offline.

```sh
typst compile --ignore-system-fonts --font-path shadcn-typeset/fonts shadcn-typeset/demo.typ
```

Use `typst watch` with the same arguments to rebuild the PDF as you edit. Omit `--ignore-system-fonts` when picking a locally installed font.

## Load the theme

```typst
#import "typeset.typ": typeset

#show: typeset.with(
  measure: "80ch",
  heading-font: "Public Sans",
  body-font: "Roboto Slab",
  mono-font: "JetBrains Mono",
  size: 18,
  leading: 1.6,
  flow: 2em,
)

= Your title

Write your document using regular Typst markup.
```

| Builder control | Typst option | Values |
| --- | --- | --- |
| Measure | `measure` | `"60ch"`, `"70ch"`, `"80ch"`, and `"90ch"` map to `28em`, `33em`, `37em`, and `42em`, as in the builder. A Typst length sets a custom maximum. Use `auto` for the full printable width. |
| Heading | `heading-font` | Any Typst font family. Use `auto` to follow the body font. |
| Body | `body-font` | Any Typst font family. |
| Mono | `mono-font` | Any Typst font family. |
| Size | `size` | Builder numbers like `14`, `15`, `16`, and `18` are CSS pixels. `18` prints at `13.5pt`. You can also pass an explicit Typst length such as `12pt`. |
| Leading | `leading` | The builder's `1.6`, `1.75`, or `1.9`, or another unitless baseline-to-baseline ratio. |
| Flow | `flow` | The builder's `1em`, `1.25em`, or `2em`, or another Typst length. |

The template centers the text column and caps it at the width inside the page margins. The default paper is US Letter with a `0.75in` minimum margin. The demo uses A4 with `0.5in` minimum margins. Set `page-width`, `page-height`, and `margin` to change the paper geometry. The `foreground`, `muted`, `rule`, and `surface` colors can also be supplied to `typeset.with`.

Roboto Slab has no italic face in the bundled family. With Roboto Slab selected, emphasis uses the italic face from Typst's bundled Libertinus Serif.

The theme styles native Typst headings, links, lists, quotes, code, tables, figures, equations, dividers, and page footnotes. Import `tasks` for static checklists or `kbd` for keyboard keys.

```typst
#import "typeset.typ": tasks, kbd

#tasks((true, [Draft]), (false, [Review]))
Press #kbd[Ctrl] + #kbd[S] to save.
```

## Sources

- [shadcn Typeset documentation](https://ui.shadcn.com/docs/typeset) and [upstream examples](https://github.com/shadcn-ui/ui/tree/3cdaa6eb2f0da27aca8598cb752c32d840e06940/apps/v4/app/%28app%29/%28typeset%29/lib/fixtures). See [LICENSE](LICENSE).
- The Article uses the fixture's [ink](https://images.unsplash.com/photo-1629968417841-d87296c4205b) and [paper](https://images.unsplash.com/photo-1637325258040-d2f09636ecf6) photos in grayscale under the [Unsplash License](https://unsplash.com/license).
- [Roboto Slab](https://github.com/google/fonts/tree/main/apache/robotoslab), [Public Sans](https://github.com/google/fonts/tree/main/ofl/publicsans), and [JetBrains Mono](https://github.com/google/fonts/tree/main/ofl/jetbrainsmono) are distributed with their license files in [fonts](fonts).
