# Screen component directional effects with uncertainty

Screen component directional effects with uncertainty

## Usage

``` r
mix_screen(object, direction = c("cox", "piepel"), reference = NULL,
                       level = 0.95, delta = 1e-5, adjust = "holm",
                       process_values = NULL, offset_value = NULL)
```

## Arguments

- object:

  A \`mix_fit\` object.

- direction:

  \`cox\` or \`piepel\`.

- reference:

  Feasible reference composition; defaults to \`spec\$center\`.

- level:

  Confidence level.

- delta:

  Finite-difference step in path coordinates.

- adjust:

  P-value adjustment method.

- process_values:

  Fixed named process settings.

- offset_value:

  Known constant offset for offset models.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

Data frame of local directional slopes, standard errors, confidence
intervals, and p-values.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 13)
fit <- mix_fit("response", d, sp)
mix_screen(fit, direction = "cox")
#>   component      slope        se       lower      upper      p_value    scale
#> 1         A -1.9684016 0.1748358 -2.34338698 -1.5934162 2.111351e-08 response
#> 2         B  1.5541790 0.1748358  1.17919364  1.9291644 3.932631e-07 response
#> 3         C  0.4142225 0.1748358  0.03923714  0.7892079 3.274126e-02 response
#>      status   p_adjusted
#> 1 two-sided 6.334053e-08
#> 2 two-sided 7.865262e-07
#> 3 two-sided 3.274126e-02
mix_screen(fit, direction = "piepel")
#>   component      slope        se       lower      upper      p_value    scale
#> 1         A -1.9684016 0.1748358 -2.34338698 -1.5934162 2.111351e-08 response
#> 2         B  1.5541790 0.1748358  1.17919364  1.9291644 3.932631e-07 response
#> 3         C  0.4142225 0.1748358  0.03923714  0.7892079 3.274126e-02 response
#>      status   p_adjusted
#> 1 two-sided 6.334053e-08
#> 2 two-sided 7.865262e-07
#> 3 two-sided 3.274126e-02
mix_screen(fit, direction = "cox", reference = c(A = .4, B = .3, C = .3), level = .9)
#>   component      slope        se         lower      upper      p_value    scale
#> 1         A -1.9458951 0.1488609 -2.2080854110 -1.6837048 3.095881e-09 response
#> 2         B  1.8872296 0.1911349  1.5505817399  2.2238775 1.093020e-07 response
#> 3         C  0.3366505 0.1911349  0.0000026046  0.6732984 9.999762e-02 response
#>      status   p_adjusted
#> 1 two-sided 9.287643e-09
#> 2 two-sided 2.186040e-07
#> 3 two-sided 9.999762e-02
```
