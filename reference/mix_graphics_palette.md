# Publication colour palettes

Publication colour palettes

## Usage

``` r
mix_graphics_palette(n=8L,type=c("categorical","sequential"),option="D")
```

## Arguments

- n:

  Number of colours.

- type:

  Categorical or sequential.

- option:

  Viridis palette option.

## Details

Categorical palette has at most eight colours; combine with shapes or
line types.

## Value

Character vector of colours.

## Examples

``` r
mix_graphics_palette(3, type = "categorical")
#> [1] "#0072B2" "#E69F00" "#009E73"
```
