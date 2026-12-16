# 1  Template Preview

## 1.1 Typography and prose

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. This paragraph includes **bold text**, *italic text*, `inline code`, and [a link](https://quarto.org). Inline math such as $E[\bar X] = \mu$ sits alongside prose,[^1] and heading levels should remain easy to scan.

Alice was beginning to get very tired of sitting by her sister on the bank, and of having nothing to do: once or twice she had peeped into the book her sister was reading, but it had no pictures or conversations in it, ‘and what is the use of a book,’ thought Alice ‘without pictures or conversations?’

Once upon a time there were four little Rabbits, and their names were—Flopsy, Mopsy, Cotton-tail, and Peter. They lived with their Mother in a sand-bank, underneath the root of a very big fir-tree.

Dorothy lived in the midst of the great Kansas prairies, with Uncle Henry, who was a farmer, and Aunt Em, who was the farmer’s wife.

Lists can come numbered:

1.  Lorem ipsum dolor sit amet, consectetur adipiscing elit.
2.  Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
    - Ut enim ad minim veniam, quis nostrud exercitation.
    - Duis aute irure dolor in reprehenderit in voluptate.
3.  Excepteur sint occaecat cupidatat non proident.

See [Figure 1.1](#fig-demo) for a figure, [Table 1.2](#tbl-demo-standalone) for a table, [Equation 1.1](#eq-demo-standard-error) for an equation, and [Listing 1.1](#lst-demo-mean) for a code listing.

This reminds me of a famous quote I once heard:

> Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer posuere erat a ante venenatis dapibus posuere velit aliquet. Donec ullamcorper nulla non metus auctor fringilla.
>
> — Lorem Ipsum

Doesn’t that just sound lovely on the ear?

$$\operatorname{Var}(\bar X) = \frac{\sigma^2}{n}$$

All children, except one, grow up. They soon know that they will grow up, and the way Wendy knew was this. One day when she was two years old she was playing in a garden, and she plucked another flower and ran with it to her mother. I suppose she must have looked rather delightful, for Mrs. Darling put her hand to her heart and cried, ‘Oh, why can’t you remain like this for ever!’ This was all that passed between them on the subject, but henceforth Wendy knew that she must grow up.

But do not forget that lists can come unnumbered:

- Lorem ipsum dolor sit amet.
- Consectetur adipiscing elit.
  - Sed do eiusmod tempor incididunt.
  - Ut labore et dolore magna aliqua.
- Ut enim ad minim veniam.

$$\operatorname{SE}(\bar X) = \frac{\sigma}{\sqrt{n}}
\tag{1.1}$$

When Mary Lennox was sent to Misselthwaite Manor to live with her uncle everybody said she was the most disagreeable-looking child ever seen. It was true, too. She had a little thin face and a little thin body, thin light hair and a sour expression. Her hair was yellow, and her face was yellow because she had been born in India and had always been ill in one way or another.

> **NOTE:**
>
> Lorem ipsum dolor sit amet, consectetur adipiscing elit. Callout text should be readable and visually distinct from the surrounding paragraphs.

> **CAUTION:**
>
> Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.

> **NOTE:**
>
> Quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat?

> **NOTE:**
>
> Lorem ipsum dolor sit amet, consectetur adipiscing elit.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Heading levels should remain easy to scan.

In the sea, once upon a time, O my Best Beloved, there was a Whale, and he ate fishes. He ate the starfish and the garfish, and the crab and the dab, and the plaice and the dace, and the skate and his mate, and the mackereel and the pickereel, and the really truly twirly-whirly eel.

## 1.2 Figures

Source code

``` r
library(ggplot2)
library(kfbmisc)
demo_plot <- function() {
  ggplot(mtcars, aes(x = wt, y = mpg)) +
    geom_point(color = kyle_color("blue"), size = 2.5) +
    labs(x = "Weight (1000 lbs)", y = "Miles per gallon") +
    theme_kyle(base_size = if (is_typst) 16 else 14, transparent = TRUE)
}
```

It works both with and without captions:

Source code

``` r
demo_plot()
```

![](template-design_files/figure-html/fig-demo-1.png)

Figure 1.1: Fuel economy versus weight

Source code

``` r
demo_plot()
```

![](template-design_files/figure-html/unnamed-chunk-3-1.png)

## 1.3 Tables

Source code

``` r
library(tinytable)
demo_table <- function() {
  mtcars |>
    head(5) |>
    subset(select = c(mpg, cyl, wt)) |>
    tt()
}
```

It works both with and without captions:

Source code

``` r
demo_table()
```

| mpg  | cyl | wt    |
|------|-----|-------|
| 21.0 | 6   | 2.620 |
| 21.0 | 6   | 2.875 |
| 22.8 | 4   | 2.320 |
| 21.4 | 6   | 3.215 |
| 18.7 | 8   | 3.440 |

Table 1.1: First five cars in mtcars

Source code

``` r
demo_table()
```

| mpg  | cyl | wt    |
|------|-----|-------|
| 21.0 | 6   | 2.620 |
| 21.0 | 6   | 2.875 |
| 22.8 | 4   | 2.320 |
| 21.4 | 6   | 3.215 |
| 18.7 | 8   | 3.440 |

## 1.4 Code listings

Source code

``` r
mean(mtcars$mpg)
```

Listing 1.1: Compute the mean miles per gallon

    [1] 20.09062

Source code

``` r
mean(mtcars$mpg)
```

    [1] 20.09062

## 1.5 Figure and table without visible code

![](template-design_files/figure-html/fig-demo-standalone-1.png)

Figure 1.2: Fuel economy versus weight

| Model      | Miles per gallon |
|:-----------|-----------------:|
| Mazda RX4  |             21.0 |
| Datsun 710 |             22.8 |

Table 1.2: Fuel economy for two cars in mtcars

[^1]: Lorem ipsum footnote text for checking footnote styling.
