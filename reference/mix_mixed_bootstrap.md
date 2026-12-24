# Bootstrap a Gaussian mixed mixture model

Propagates fixed effects and variance-component uncertainty in Gaussian
mixed mixture models, with optional finite-support reoptimization of
population means.

## Usage

``` r
mix_mixed_bootstrap(object, B = 1000L,
  method = c("parametric", "cluster"), groups = NULL,
  newdata = NULL, candidates = NULL,
  goal = c("maximize", "minimize", "target", "cost"),
  target = NULL, response_bounds = c(-Inf, Inf), costs = NULL,
  amount = 1, level = .95, seed = 1L, min_success = .8, workers = 1L)
```

## Arguments

- object:

  Gaussian `mix_fit_mixed` object fitted with lmer.

- B:

  Number of attempted replicates (2 to 10000).

- method:

  Unconditional parametric simulation or whole-cluster cases bootstrap.

- groups:

  For cluster resampling, all simple random-intercept grouping columns,
  ordered outermost to innermost; IDs must be globally nested.

- newdata:

  Optional feasible prediction settings for population means.

- candidates:

  Optional finite feasible candidate data frame for reoptimization;
  process settings must be supplied as columns.

- goal:

  Maximize, minimize, target or cost.

- target:

  Finite target for target optimization.

- response_bounds:

  Lower and upper bounds on the fitted mean.

- costs:

  Named nonnegative unit costs for all components, required for cost
  optimization.

- amount:

  Positive total amount for linear ingredient cost.

- level:

  Marginal percentile confidence level.

- seed:

  Nonnegative integer seed; caller RNG state restored.

- min_success:

  Minimum accepted refit fraction for reporting intervals.

- workers:

  Number of PSOCK workers (1 to 100); matching installed package
  required for parallel execution.

## Details

Parametric simulation generates new random effects and errors with the
original design held fixed. Cluster cases resamples independent outer
clusters intact and relabels all nested identifiers; simple globally
nested random-intercept grouping columns are required. Choose cluster
cases only if independent outer clusters are exchangeable sampling
units; for fixed blocks or few blocks prefer the parametric approach
under a credible Gaussian model. Singular boundary refits are flagged
and retained if converged. Nonconverged or failed refits are excluded
and recorded. Nonfinite predictions are flagged separately; accepted
coefficient and variance draws are retained. All intervals are marginal
percentiles; optimum summaries additionally condition on feasibility.
Ties select the first stored candidate. No future-observation intervals,
BCa, continuous optimality, GLS, or GLMM are provided. PSOCK execution
uses one predetermined seed per replicate. Diagnostics report counts,
explicit denominators and binomial Monte Carlo standard errors for
replicate event frequencies (not confidence intervals for scientific
parameters).

## Value

List of coefficient, variance/covariance, population mean and optional
optimum draws, intervals, replicate diagnostics and candidate selection
frequencies.

## Examples

``` r
if (requireNamespace("lme4", quietly = TRUE)) {
  sp <- mix_spec(c("A", "B"))
  d <- mix_split_plot_design(sp, list(temp = c(20, 40)), "temp",
    blocks = 8, whole_plot_reps = 2, base_type = "simplex_lattice", degree = 1)$data
  set.seed(81)
  b <- rnorm(max(d$.block)); w <- rnorm(max(d$.whole_plot), sd = .5)
  d$y <- with(d, 2*A + 4*B + .05*temp + b[.block] + w[.whole_plot]) +
    rnorm(nrow(d), sd = .2)
  f <- mix_fit_mixed("y", d, sp, random = "(1|.block)+(1|.whole_plot)",
    model = "scheffe_linear", process = "temp", process_order = 1)
  # Small B for demonstration only.
  bt <- mix_mixed_bootstrap(f, B = 10, method = "parametric", seed = 81)
  bt$diagnostics
}
#>                    metric count denominator rate mcse
#> 1          accepted_refit    10          10    1    0
#> 2            refit_failed     0          10    0    0
#> 3            nonconverged     0          10    0    0
#> 4       prediction_failed     0          10    0    0
#> 5 singular_given_accepted     0          10    0    0
```
