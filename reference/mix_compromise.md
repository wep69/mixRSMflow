# Finite-support Pareto compromise and weight sensitivity

Compare feasible finite-support candidates using exact Pareto dominance,
weighted loss, ideal distance, range-normalized TOPSIS and epsilon
constraints.

## Usage

``` r
mix_compromise(object, include_cost = FALSE, weights = NULL, epsilon = NULL,
               primary = NULL, weight_scenarios = NULL, tie_tol = 1e-10)
```

## Arguments

- object:

  A `mix_multiopt` result with candidate predictions and feasibility
  flags.

- include_cost:

  Include total ingredient cost as a minimized objective.

- weights:

  Positive finite named objective weights; default equal. Use `.cost`
  for cost.

- epsilon:

  Optional named lower bounds on oriented utilities: response for
  maximize, negative response for minimize, negative absolute deviation
  for target, negative cost for `.cost`.

- primary:

  Optional objective name to maximize in oriented units after epsilon
  filtering.

- weight_scenarios:

  Numeric matrix or data frame with named objective columns and one
  positive weight vector per row.

- tie_tol:

  Nonnegative absolute tolerance on normalized compromise scores and
  native units for primary ties.

## Details

The loss is weighted L1 shortfall from the ideal and ideal distance is
weighted L2 distance. TOPSIS uses range-normalized utilities with
weighted coordinates. Constant objectives are removed before weight
normalization; if all are constant every candidate ties. The
normalization is fixed using the original feasible support before
epsilon filtering. All tied nondominated candidates are retained.
Scenario counts are not probabilities. Existing hard constraints and
desirability threshold are inherited from the input object.

## Value

List of candidate scores, Pareto alternatives, selected row IDs, epsilon
solution, normalization and weight sensitivity. No continuous global
optimality claim.

## See also

[`mix_multiopt`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md)

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
d$z <- with(d, 5*A + 3*B + 2*C) + rep(c(.05, -.05), nrow(d)/2)
mf <- mix_multi_fit(c("y", "z"), d, sp, model = "scheffe_linear")
op <- mix_multiopt(mf, c(y = "maximize", z = "minimize"),
  list(y = list(low = 1, high = 6), z = list(low = 1, high = 6)),
  resolution = 5, random_candidates = 0)
mix_compromise(op)$selected
#> $loss
#> [1] 16
#> 
#> $ideal_distance
#> [1] 16
#> 
#> $topsis
#> [1] 16
#> 
```
