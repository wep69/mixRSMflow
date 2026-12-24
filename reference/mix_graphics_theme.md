# Publication graphics theme

Publication graphics theme

## Usage

``` r
mix_graphics_theme(base_size=11, base_family="sans")
```

## Arguments

- base_size:

  Font size in points.

- base_family:

  Installed font family.

## Details

Apply to Cartesian plots; ternary plots have their own geometry-specific
theme.

## Value

A ggplot2 theme.

## Examples

``` r
ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
  ggplot2::geom_point() + mix_graphics_theme(base_size = 12)
```
