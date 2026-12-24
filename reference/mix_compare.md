# Compare fitted mixture models without selecting solely by one metric

Compare fitted mixture models without selecting solely by one metric

## Usage

``` r
mix_compare(..., criterion = NULL)
```

## Arguments

- criterion:

  Optional ordering criterion: \`AIC\`, \`BIC\`, \`RMSE\`, or \`PRESS\`.

- ...:

  Additional arguments passed to or from other methods.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

Comparison table with model size, fit, prediction, and conditioning
metrics, including adjusted R-squared for Gaussian models when defined.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 10)
f1 <- mix_fit("response", d, sp, model = "scheffe_linear")
f2 <- mix_fit("response", d, sp, model = "scheffe_quadratic")
mix_compare(f1, f2, criterion = "PRESS")
#>   id             model engine  n p       AIC       BIC      RMSE     PRESS
#> 1  2 scheffe_quadratic     lm 20 6 -18.82107 -11.85094 0.1065154 0.4218763
#> 2  1    scheffe_linear     lm 20 3  15.71855  19.70148 0.2934715 2.3311682
#>   condition_number        R2 R2_adjusted R2_predicted  R2_type
#> 1         8.443439 0.9795352   0.9722264    0.9619515 centered
#> 2         1.490712 0.8446491   0.8263725    0.7897550 centered
f3 <- mix_fit("response", d, sp, model = "scheffe_special_cubic")
mix_compare(f1, f2, f3, criterion = "AIC")
#>   id                 model engine  n p       AIC       BIC      RMSE     PRESS
#> 1  3 scheffe_special_cubic     lm 20 7 -18.87122 -10.90537 0.1011937 0.4487007
#> 2  2     scheffe_quadratic     lm 20 6 -18.82107 -11.85094 0.1065154 0.4218763
#> 3  1        scheffe_linear     lm 20 3  15.71855  19.70148 0.2934715 2.3311682
#>   condition_number        R2 R2_adjusted R2_predicted  R2_type
#> 1        59.915933 0.9815291   0.9730040    0.9595323 centered
#> 2         8.443439 0.9795352   0.9722264    0.9619515 centered
#> 3         1.490712 0.8446491   0.8263725    0.7897550 centered
mix_compare(f1, f2)
#>   id             model engine  n p       AIC       BIC      RMSE     PRESS
#> 1  1    scheffe_linear     lm 20 3  15.71855  19.70148 0.2934715 2.3311682
#> 2  2 scheffe_quadratic     lm 20 6 -18.82107 -11.85094 0.1065154 0.4218763
#>   condition_number        R2 R2_adjusted R2_predicted  R2_type
#> 1         1.490712 0.8446491   0.8263725    0.7897550 centered
#> 2         8.443439 0.9795352   0.9722264    0.9619515 centered
```
