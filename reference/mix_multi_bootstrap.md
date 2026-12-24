# Joint bootstrap and finite-support multiresponse reoptimization

Resamples aligned response vectors jointly, refits fixed model terms and
reoptimizes over the original finite candidate support.

## Usage

``` r
mix_multi_bootstrap(object, B = 1000L,
  method = c("residual", "parametric", "pairs"), level = .95,
  seed = 1L, workers = 1L)
```

## Arguments

- object:

  Result of
  [`mix_multiopt()`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md).

- B:

  Attempted replicates, from 2 to 100000.

- method:

  Residual, parametric or pairs.

- level:

  Confidence level.

- seed:

  Nonnegative integer seed; caller RNG state restored.

- workers:

  Number of PSOCK workers, or one for serial execution.

## Details

Requires independent Gaussian linear observations, unit weights and
identical source data and row order. Residual and parametric methods
require identical design matrices; pairs allows different fixed bases.
Parametric covariance is estimated by the residual crossproduct divided
by residual degrees of freedom. Residual vectors are centered after
leverage adjustment. All constraints, costs, process settings and
desirability parameters are held fixed. No-feasible-candidate draws are
distinguished from numerical failures. Ties use the first candidate in
the stored order. Intervals are marginal percentiles conditional on
successful evaluation and, for optimum estimands, a feasible optimum.
Selection frequencies are not predictive specification probabilities. No
continuous global optimum, BCa, or dependent-data inference is claimed.

## Value

List of coefficient, fixed-mean and optimum draws, intervals, residual
covariance, candidate selection frequencies, and replicate status.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep = 3, seed = 23)
f <- mix_multi_fit(c("quality", "stability"), d, sp, model = "scheffe_linear")
op <- mix_multiopt(f, c(quality="maximize", stability="maximize"),
 list(quality=list(low=0, high=20), stability=list(low=0, high=20)),
 resolution=4, random_candidates=0, compute_pareto=FALSE)
b <- mix_multi_bootstrap(op, B=20, method="parametric")
b$intervals
#>          estimand                 term  estimate  n   std_error     lower
#> 1     coefficient            quality:A 4.6689064 20 0.113858566 4.5062095
#> 2     coefficient            quality:B 6.6415703 20 0.150992276 6.4492906
#> 3     coefficient            quality:C 6.9157274 20 0.119854852 6.6924354
#> 4     coefficient          stability:A 7.4768027 20 0.097495179 7.2986015
#> 5     coefficient          stability:B 4.4154379 20 0.087509798 4.2634410
#> 6     coefficient          stability:C 7.7331553 20 0.091826314 7.6164057
#> 7      fixed_mean              quality 6.9157274 20 0.119854852 6.6924354
#> 8      fixed_mean            stability 7.7331553 20 0.091826314 7.6164057
#> 9      fixed_mean overall_desirability 0.3656515 20 0.004643299 0.3585406
#> 10 finite_optimum                    A 0.0000000 20 0.000000000 0.0000000
#> 11 finite_optimum                    B 0.0000000 20 0.000000000 0.0000000
#> 12 finite_optimum                    C 1.0000000 20 0.000000000 1.0000000
#> 13 finite_optimum              quality 6.9157274 20 0.119854852 6.6924354
#> 14 finite_optimum            stability 7.7331553 20 0.091826314 7.6164057
#> 15 finite_optimum overall_desirability 0.3656515 20 0.004643299 0.3585406
#> 16 finite_optimum                .cost        NA  0          NA        NA
#>        upper
#> 1  4.8479747
#> 2  6.9719950
#> 3  7.1139028
#> 4  7.6297447
#> 5  4.5513510
#> 6  7.9075365
#> 7  7.1139028
#> 8  7.9075365
#> 9  0.3734544
#> 10 0.0000000
#> 11 0.0000000
#> 12 1.0000000
#> 13 7.1139028
#> 14 7.9075365
#> 15 0.3734544
#> 16        NA
```
