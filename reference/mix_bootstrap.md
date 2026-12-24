# Bootstrap coefficients, mean predictions and finite-grid optima

Re-estimates coefficients and optional mean predictions by resampling
independent Gaussian linear observations.

## Usage

``` r
mix_bootstrap(object, B = 1000L, method = c("residual", "parametric", "pairs"),
  level = .95, interval = c("percentile", "bca"), newdata = NULL,
  new_offset = NULL, goal = NULL, target = NULL, seed = 1L, workers = 1L)
```

## Arguments

- object:

  Gaussian linear mixture fit with positive residual variance.

- B:

  Number of attempted replicates (at least two).

- method:

  Residual, parametric, or pairs resampling.

- level:

  Confidence level.

- interval:

  Percentile or BCa.

- newdata:

  Optional fixed prediction or optimization candidates.

- new_offset:

  Known offsets at new data, if required.

- goal:

  Optional maximize, minimize or target objective on the candidate set.

- target:

  Target response for target goal.

- seed:

  Integer seed; RNG state restored on exit.

- workers:

  Number of PSOCK workers, or one for serial execution.

## Details

Residual resampling assumes unit weights and uses centered
leverage-adjusted residuals. Parametric resampling simulates Gaussian
observations with known relative precision weights. Pairs resampling
assumes exchangeable independent observations and may lose model rank.
BCa is provided only for coefficients and mean predictions with pairs
resampling; undefined or tail-resolution-limited intervals are
explicitly flagged. Optimum intervals are marginal percentiles over a
finite candidate set, not a guarantee of a global continuous optimum. No
support for dependent blocks or clusters is claimed.

## Value

A list with interval table, successful draws, replicate counts, failure
details, and configuration.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 3)
f <- mix_fit("response", d, sp)
mix_bootstrap(f, B = 20, seed = 12)$intervals
#>      estimand term   estimate  std_error      lower      upper status
#> 1 coefficient    A  4.7034111 0.08115321  4.6448616  4.9025941     ok
#> 2 coefficient    B  6.3542456 0.06783099  6.2572630  6.4744377     ok
#> 3 coefficient    C  7.1730860 0.11119456  6.9651083  7.3160280     ok
#> 4 coefficient  A:B  2.5821608 0.34549557  1.9333253  3.0312950     ok
#> 5 coefficient  A:C -2.9886006 0.48028578 -3.5846720 -1.9988229     ok
#> 6 coefficient  B:C -0.2531163 0.39351687 -0.8498898  0.3199699     ok
```
