# Diagnose a fitted mixture model

Diagnose a fitted mixture model

## Usage

``` r
mix_diagnose(object, hat_matrix = FALSE)
```

## Arguments

- object:

  A \`mix_fit\` object.

- hat_matrix:

  Return the full weighted-space hat matrix.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

A \`mix_diagnostics\` object with observation-level and matrix
diagnostics.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 9)
fit <- mix_fit("response", d, sp)
mix_diagnose(fit)
#> <mix_diagnostics>
#>  Rank: 6 / 6  Condition number: 8.4434 
#>  .row   fitted    residual  leverage cooks_distance standardized_residual
#>     1 4.622658 -0.06068126 0.4650673    0.021415558            -0.3844430
#>     2 4.622658 -0.06962048 0.4650673    0.028189942            -0.4410769
#>     3 6.183123  0.09140067 0.4650673    0.048586873             0.5790642
#>     4 6.183123  0.06690810 0.4650673    0.026036199             0.4238928
#>     5 7.157858  0.12067756 0.4650673    0.084698011             0.7645464
#>     6 7.157858 -0.17149473 0.4650673    0.171049465            -1.0864960
#>     7 6.081991  0.18256682 0.3678451    0.109790372             1.0639887
#>     8 6.081991 -0.03526508 0.3678451    0.004096475            -0.2055228
#>     9 5.300920 -0.02057540 0.3678451    0.001394495            -0.1199122
#>    10 5.300920 -0.04124881 0.3678451    0.005604584            -0.2403956
#>  studentized_deleted     dffits press_residual
#>           -0.3724296 -0.3472582    -0.11343720
#>           -0.4280167 -0.3990884    -0.13014812
#>            0.5648051  0.5266317     0.17086389
#>            0.4111201  0.3833338     0.12507762
#>            0.7526146  0.7017477     0.22559393
#>           -1.0941171 -1.0201691    -0.32059126
#>            1.0694349  0.8157839     0.28880078
#>           -0.1983462 -0.1513020    -0.05578551
#>           -0.1156097 -0.0881891    -0.03254803
#>           -0.2321306 -0.1770733    -0.06525111
dg <- mix_diagnose(fit)
names(dg)
#> [1] "observations"            "condition_number"       
#> [3] "singular_values"         "coefficient_correlation"
#> [5] "rank"                    "p"                      
#> [7] "n"                       "warnings"               
#> [9] "hat_matrix"             
fit2 <- mix_fit("response", d, sp, model = "scheffe_linear")
mix_diagnose(fit2)
#> <mix_diagnostics>
#>  Rank: 3 / 3  Condition number: 1.4907 
#>  .row   fitted    residual  leverage cooks_distance standardized_residual
#>     1 4.655881 -0.09390454 0.2722222    0.013023983            -0.3231991
#>     2 4.655881 -0.10284375 0.2722222    0.015621636            -0.3539660
#>     3 6.495562 -0.22103805 0.2722222    0.072161368            -0.7607652
#>     4 6.495562 -0.24553063 0.2722222    0.089039355            -0.8450633
#>     5 6.906546  0.37198906 0.2722222    0.204376516             1.2803059
#>     6 6.906546  0.07981676 0.2722222    0.009409333             0.2747120
#>     7 5.575721  0.68883616 0.1055556    0.179908175             2.1385638
#>     8 5.575721  0.47100425 0.1055556    0.084114077             1.4622819
#>     9 5.781214 -0.50086895 0.1055556    0.095118992            -1.5550000
#>    10 5.781214 -0.52154236 0.1055556    0.103133131            -1.6191827
#>  studentized_deleted     dffits press_residual
#>           -0.3145170 -0.1923563     -0.1290291
#>           -0.3446699 -0.2107976     -0.1413120
#>           -0.7509442 -0.4592721     -0.3037164
#>           -0.8376137 -0.5122785     -0.3373703
#>            1.3066719  0.7991512      0.5111300
#>            0.2671033  0.1633585      0.1096719
#>            2.4266493  0.8336253      0.7701274
#>            1.5172474  0.5212190      0.5265886
#>           -1.6288542 -0.5595592     -0.5599777
#>           -1.7080591 -0.5867684     -0.5830908
```
