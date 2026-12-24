# Assess approximate rotatability through radial prediction-variance dispersion

Assess approximate rotatability through radial prediction-variance
dispersion

## Usage

``` r
mix_rotatability(design, spec = NULL, model = "scheffe_quadratic", bins = 6L, resolution
= 18L)
```

## Arguments

- design:

  A \`mix_design\` or data frame.

- spec:

  Mixture specification when \`design\` is a data frame.

- model:

  Model basis.

- bins:

  Number of radial bins in independent coordinates.

- resolution:

  Evaluation-grid resolution.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

A \`mix_rotatability\` object. A score near one indicates low
within-radius variance dispersion.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)
mix_rotatability(d, model = "scheffe_quadratic", resolution = 8)
#> <mix_rotatability> Score: 0.96205 
#>  bin    radius      mean          sd         cv   n
#>    1 0.1453853 0.3155560 0.008869676 0.02810809 261
#>    2 0.2638299 0.3303431 0.034094101 0.10320816 260
#>    3 0.3363383 0.3520785 0.062843068 0.17849161 260
#>    4 0.4024442 0.3938788 0.105730971 0.26843530 260
#>    5 0.4873294 0.3463754 0.074617547 0.21542392 259
#>    6 0.6291871 0.4221694 0.115603633 0.27383236 261
#> Score is a numerical diagnostic, not a formal proof of exact rotatability. 
mix_rotatability(d, model = "scheffe_linear", resolution = 8)
#> <mix_rotatability> Score: 0.9932 
#>  bin    radius      mean          sd         cv   n
#>    1 0.1453853 0.1144019 0.008584188 0.07503537 261
#>    2 0.2638299 0.1420746 0.007153890 0.05035304 260
#>    3 0.3363383 0.1681120 0.008061226 0.04795152 260
#>    4 0.4024442 0.1973864 0.009046959 0.04583374 260
#>    5 0.4873294 0.2429928 0.016989442 0.06991747 259
#>    6 0.6291871 0.3401396 0.052174796 0.15339231 261
#> Score is a numerical diagnostic, not a formal proof of exact rotatability. 
mix_rotatability(d, model = "scheffe_quadratic", bins = 4, resolution = 8)
#> <mix_rotatability> Score: 0.95805 
#>  bin    radius      mean         sd         cv   n
#>    1 0.1783860 0.3182391 0.01708127 0.05367435 391
#>    2 0.3185650 0.3470724 0.05655154 0.16293872 390
#>    3 0.4224397 0.3808598 0.10094293 0.26503963 390
#>    4 0.5905645 0.3942836 0.10838878 0.27490055 390
#> Score is a numerical diagnostic, not a formal proof of exact rotatability. 
```
