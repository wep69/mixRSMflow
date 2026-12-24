# Evaluate information and prediction-variance properties of a mixture design

Evaluate information and prediction-variance properties of a mixture
design

## Usage

``` r
mix_design_eval(design,spec=NULL,model="scheffe_quadratic",evaluation=NULL,resolution=15L,
                process=NULL,process_order=2L,mixture_process=FALSE,
                reference=NULL, integration_n=1000L, integration_seed=11L,
                g_evaluation=NULL,tol=1e-9,evaluation_weights=NULL)
```

## Arguments

- design:

  A \`mix_design\` or data frame.

- spec:

  Mixture specification when \`design\` is a data frame.

- model:

  Model basis.

- evaluation:

  Optional prediction-evaluation set.

- resolution:

  Evaluation-grid resolution.

- process:

  Optional process-variable names.

- process_order:

  Process polynomial order.

- mixture_process:

  Include mixture-process interactions.

- reference:

  Optional reference design for relative efficiency calculations.

- integration_n:

  Number of independent uniform rejection draws.

- integration_seed:

  Seed for integration.

- g_evaluation:

  Optional separate finite support for G.

- evaluation_weights:

  Optional nonnegative weights for explicit evaluation rows.

- tol:

  Relative singular-value threshold.

## Details

Measures D, A, I, G and E use normalized information X'X/n. A, I and G
are losses. D and E are scores. FDS uses uniform rejection draws or the
user-provided discrete set with equal or specified weights. VDG
summaries remain unweighted; vif_uncentered is a basis-dependent
diagnostic. G is a finite-support approximation. Unscaled measures are
returned separately. This help page is a prebuilt source-snapshot
reference. The roxygen2 comments in the R source are authoritative and
should be regenerated with roxygen2 during the local release gate.

## Value

A \`mix_design_evaluation\` object containing information criteria, FDS,
and VDG data, and a numeric vector \`prediction_variance\` of
evaluation-grid variances.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)
ev <- mix_design_eval(d, model = "scheffe_quadratic", resolution = 8)
head(ev$fds)
#>   fraction prediction_variance scaled_prediction_variance
#> 1    0.001           0.2550088                   2.550088
#> 2    0.002           0.2555769                   2.555769
#> 3    0.003           0.2555892                   2.555892
#> 4    0.004           0.2558446                   2.558446
#> 5    0.005           0.2561047                   2.561047
#> 6    0.006           0.2570585                   2.570585
ev2 <- mix_design_eval(d, model = "scheffe_special_cubic", resolution = 8)
ev3 <- mix_design_eval(d, model = "scheffe_linear", resolution = 8)
head(ev3$vdg)
#>     n      mean       q50       q90       max
#> 1 100 0.1070439 0.1074776 0.1121732 0.1130496
#> 2 100 0.1210137 0.1206764 0.1277968 0.1292474
#> 3 100 0.1374395 0.1376278 0.1439436 0.1458364
#> 4 100 0.1534913 0.1542739 0.1593268 0.1617977
#> 5 100 0.1709237 0.1709393 0.1773201 0.1786415
#> 6 100 0.1862965 0.1859033 0.1929229 0.1950755
```
