# Bootstrap specification conformity and finite-support stability

Calculates marginal and joint specification frequencies on the stored
candidate support, measures mean and predictive uncertainty, and
evaluates optimization stability.

## Usage

``` r
mix_conformity(object, B = 1000L,
  method = c("parametric", "residual", "pairs"),
  type = c("future", "mean"), min_probability = .95,
  near_tol = .01, pareto = FALSE, include_cost = FALSE,
  seed = 1L, workers = 1L)
```

## Arguments

- object:

  Result from
  [`mix_multiopt()`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md)
  with at least one explicit finite response specification.

- B:

  Attempted bootstrap replicates (2–100000).

- method:

  Joint bootstrap method.

- type:

  Future computes both mean and future conformity; mean computes only
  mean conformity.

- min_probability:

  Minimum estimated joint conformity for risk selection, between zero
  and one.

- near_tol:

  Absolute near-optimal score tolerance, in desirability or total cost
  units.

- pareto:

  Compute replicate Pareto membership; limited to 500 candidates and 50
  million squared-support operations.

- include_cost:

  Include cost as a minimized Pareto objective (requires finite costs
  and Pareto enabled).

- seed:

  Nonnegative integer seed; caller RNG state restored.

- workers:

  Number of workers for joint refits.

## Details

The requirements of
[`mix_multi_bootstrap()`](https://wep69.github.io/mixRSMflow/reference/mix_multi_bootstrap.md)
apply. Future conformity requires a common model matrix and Gaussian
residual covariance. It uses a fixed plug-in covariance and adds an
independent residual vector to each refitted mean, with common random
numbers across candidate locations. It is a model-based approximation
for a single new response vector at each candidate, not simultaneous
conformity across locations or a process capability guarantee. Mean
conformity is a bootstrap frequency, not a posterior probability.
Explicit response bounds are applied without numerical slack to the
conformity frequencies. Unbounded responses impose no specification.
Near-optimal and Pareto frequencies use the original optimization
tolerances, budget and minimum desirability, with unconditional
frequencies over evaluated refits and conditional frequencies over
refits with at least one feasible candidate. Exact optimum selection
uses the first tied candidate in stored order. Risk selection replaces
deterministic response bounds with the empirical joint probability
threshold and retains the budget and nominal minimum desirability;
ranking uses the nominal objective. Frequencies and Monte Carlo standard
errors condition on evaluated refits, not all attempts. Half-run
estimates refer to the first half of evaluated refits; Monte Carlo
standard errors at zero or one do not certify certainty. No
continuous-domain certificate, coverage guarantee, mixed-model
predictive distribution, or covariance-parameter resampling is provided.

## Value

List with candidate map, long-form marginal table, risk-selected rows,
risk status, diagnostics and joint bootstrap object. Mean SE is the
bootstrap SD; future SD is its quadrature sum with the plug-in residual
SD.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep = 3, seed = 23)
f <- mix_multi_fit(c("quality", "stability"), d, sp, model="scheffe_linear")
op <- mix_multiopt(f, c(quality="maximize", stability="maximize"),
 list(quality=list(low=0, high=20), stability=list(low=0, high=20)),
 constraints=list(quality=c(min=0)), resolution=4,
 random_candidates=0, compute_pareto=FALSE)
z <- mix_conformity(op, B=20, pareto=TRUE)
z$map
#>      candidate_id          A          B          C mean_probability mean_mcse
#> X               1 0.33333333 0.33333333 0.33333333                1         0
#> X.1             2 0.50000000 0.25000000 0.25000000                1         0
#> X.2             3 0.25000000 0.50000000 0.25000000                1         0
#> X.3             4 0.25000000 0.25000000 0.50000000                1         0
#> X.4             5 0.66666667 0.16666667 0.16666667                1         0
#> X.5             6 0.16666667 0.66666667 0.16666667                1         0
#> X.6             7 0.16666667 0.16666667 0.66666667                1         0
#> X.7             8 0.83333333 0.08333333 0.08333333                1         0
#> X.8             9 0.08333333 0.83333333 0.08333333                1         0
#> X.9            10 0.08333333 0.08333333 0.83333333                1         0
#> X.10           11 1.00000000 0.00000000 0.00000000                1         0
#> X.11           12 0.00000000 1.00000000 0.00000000                1         0
#> X.12           13 0.00000000 0.00000000 1.00000000                1         0
#> X.13           14 0.00000000 0.25000000 0.75000000                1         0
#> X.14           15 0.00000000 0.50000000 0.50000000                1         0
#> X.15           16 0.00000000 0.75000000 0.25000000                1         0
#> X.16           17 0.25000000 0.00000000 0.75000000                1         0
#> X.17           18 0.25000000 0.75000000 0.00000000                1         0
#> X.18           19 0.50000000 0.00000000 0.50000000                1         0
#> X.19           20 0.50000000 0.50000000 0.00000000                1         0
#> X.20           21 0.75000000 0.00000000 0.25000000                1         0
#> X.21           22 0.75000000 0.25000000 0.00000000                1         0
#>      future_probability future_mcse mean_probability_half
#> X                     1           0                     1
#> X.1                   1           0                     1
#> X.2                   1           0                     1
#> X.3                   1           0                     1
#> X.4                   1           0                     1
#> X.5                   1           0                     1
#> X.6                   1           0                     1
#> X.7                   1           0                     1
#> X.8                   1           0                     1
#> X.9                   1           0                     1
#> X.10                  1           0                     1
#> X.11                  1           0                     1
#> X.12                  1           0                     1
#> X.13                  1           0                     1
#> X.14                  1           0                     1
#> X.15                  1           0                     1
#> X.16                  1           0                     1
#> X.17                  1           0                     1
#> X.18                  1           0                     1
#> X.19                  1           0                     1
#> X.20                  1           0                     1
#> X.21                  1           0                     1
#>      future_probability_half feasible_frequency near_optimum_frequency
#> X                          1                  1                      0
#> X.1                        1                  1                      0
#> X.2                        1                  1                      0
#> X.3                        1                  1                      0
#> X.4                        1                  1                      0
#> X.5                        1                  1                      0
#> X.6                        1                  1                      0
#> X.7                        1                  1                      0
#> X.8                        1                  1                      0
#> X.9                        1                  1                      0
#> X.10                       1                  1                      0
#> X.11                       1                  1                      0
#> X.12                       1                  1                      1
#> X.13                       1                  1                      0
#> X.14                       1                  1                      0
#> X.15                       1                  1                      0
#> X.16                       1                  1                      0
#> X.17                       1                  1                      0
#> X.18                       1                  1                      0
#> X.19                       1                  1                      0
#> X.20                       1                  1                      0
#> X.21                       1                  1                      0
#>      near_given_feasible_rep pareto_frequency pareto_given_feasible_rep
#> X                          0             0.00                      0.00
#> X.1                        0             0.00                      0.00
#> X.2                        0             0.00                      0.00
#> X.3                        0             0.00                      0.00
#> X.4                        0             0.00                      0.00
#> X.5                        0             0.00                      0.00
#> X.6                        0             0.00                      0.00
#> X.7                        0             0.00                      0.00
#> X.8                        0             0.00                      0.00
#> X.9                        0             0.00                      0.00
#> X.10                       0             0.00                      0.00
#> X.11                       0             0.15                      0.15
#> X.12                       1             1.00                      1.00
#> X.13                       0             0.15                      0.15
#> X.14                       0             0.15                      0.15
#> X.15                       0             0.15                      0.15
#> X.16                       0             0.00                      0.00
#> X.17                       0             0.00                      0.00
#> X.18                       0             0.00                      0.00
#> X.19                       0             0.00                      0.00
#> X.20                       0             0.00                      0.00
#> X.21                       0             0.00                      0.00
#>      optimum_frequency nominal_desirability cost risk_pass
#> X                    0            0.3152144   NA      TRUE
#> X.1                  0            0.3113749   NA      TRUE
#> X.2                  0            0.3056351   NA      TRUE
#> X.3                  0            0.3278354   NA      TRUE
#> X.4                  0            0.3068185   NA      TRUE
#> X.5                  0            0.2951089   NA      TRUE
#> X.6                  0            0.3404480   NA      TRUE
#> X.7                  0            0.3015127   NA      TRUE
#> X.8                  0            0.2835305   NA      TRUE
#> X.9                  0            0.3530531   NA      TRUE
#> X.10                 0            0.2954170   NA      TRUE
#> X.11                 0            0.2707648   NA      TRUE
#> X.12                 1            0.3656515   NA      TRUE
#> X.13                 0            0.3437699   NA      TRUE
#> X.14                 0            0.3208408   NA      TRUE
#> X.15                 0            0.2966211   NA      TRUE
#> X.16                 0            0.3490323   NA      TRUE
#> X.17                 0            0.2821946   NA      TRUE
#> X.18                 0            0.3318526   NA      TRUE
#> X.19                 0            0.2899428   NA      TRUE
#> X.20                 0            0.3140202   NA      TRUE
#> X.21                 0            0.2943002   NA      TRUE
```
