# ANOVA and pure-error/lack-of-fit decomposition for mixture models

ANOVA and pure-error/lack-of-fit decomposition for mixture models

## Usage

``` r
mix_anova(object, replicate_by = NULL)
```

## Arguments

- object:

  A \`mix_fit\` object.

- replicate_by:

  Optional columns defining replicated design points. By default,
  mixture components plus process variables are used.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

Data frame containing regression, residual, lack-of-fit, pure-error, and
total components.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 3, seed = 8)
fit <- mix_fit("response", d, sp, model = "scheffe_quadratic")
mix_anova(fit)
#>        source df         SS         MS          F      p_value
#> 1  Regression  5 13.1941741 2.63883483 65.4000526 3.434574e-13
#> 2    Residual 24  0.9683790 0.04034912         NA           NA
#> 3 Lack of fit  4  0.1044751 0.02611877  0.6046685 6.637846e-01
#> 4  Pure error 20  0.8639039 0.04319519         NA           NA
#> 5       Total 29 14.1625531         NA         NA           NA
mix_anova(fit, replicate_by = c("A", "B", "C"))
#>        source df         SS         MS          F      p_value
#> 1  Regression  5 13.1941741 2.63883483 65.4000526 3.434574e-13
#> 2    Residual 24  0.9683790 0.04034912         NA           NA
#> 3 Lack of fit  4  0.1044751 0.02611877  0.6046685 6.637846e-01
#> 4  Pure error 20  0.8639039 0.04319519         NA           NA
#> 5       Total 29 14.1625531         NA         NA           NA
fit2 <- mix_fit("response", d, sp, model = "scheffe_linear")
mix_anova(fit2)
#>        source df         SS         MS         F      p_value
#> 1  Regression  2 11.8742478 5.93712392 70.052867 2.056021e-11
#> 2    Residual 27  2.2883053 0.08475205        NA           NA
#> 3 Lack of fit  7  1.4244014 0.20348591  4.710846 2.929192e-03
#> 4  Pure error 20  0.8639039 0.04319519        NA           NA
#> 5       Total 29 14.1625531         NA        NA           NA
```
