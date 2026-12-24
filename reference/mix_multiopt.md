# Multiresponse desirability, constraints, and Pareto optimization

Multiresponse desirability, constraints, and Pareto optimization

## Usage

``` r
mix_multiopt(object,goals,settings,response_weights=NULL,constraints=NULL,
                         resolution=25L,random_candidates=5000L,seed=1L,
                         method=c("grid","hybrid"),objective=c("desirability","cost"),
                         costs=NULL,amount=1,budget=NULL,min_desirability=NULL,
                         process_values=NULL,offset_values=NULL,n_starts=5L,max_iter=12L,
                         line_points=9L,opt_tol=1e-7,response_tol=1e-7,
                         compute_pareto=TRUE)
```

## Arguments

- object:

  A \`mix_multi_fit\` object or named list of \`mix_fit\` objects.

- goals:

  Named character vector (\`maximize\`, \`minimize\`, \`target\`).

- settings:

  Named list; each response entry contains \`low\`, \`high\`, and
  optionally \`target\`, \`weight\`, \`weight_low\`, \`weight_high\`.
  The last two are separate target-side exponents.

- response_weights:

  Relative weights in the geometric mean of desirabilities.

- constraints:

  Optional named list of response bounds such as
  \`list(y1=c(min=5,max=10))\`.

- resolution:

  Feasible-grid resolution.

- random_candidates:

  Number of random feasible points.

- seed:

  Random seed.

- method:

  \`grid\` (legacy default) or \`hybrid\` multi-start chord refinement.

- objective:

  \`desirability\` or \`cost\`; cost requires explicit response
  constraints.

- costs:

  Named finite nonnegative unit costs for all ingredients.

- amount:

  Positive total quantity; must match fixed mixture-amount settings when
  costs are used.

- budget:

  Optional maximum total ingredient cost; requires costs.

- min_desirability:

  Optional minimum global desirability in \[0,1\].

- process_values:

  Named fixed numeric settings for the union of process variables;
  required when present.

- offset_values:

  Named fixed offsets for fitted responses with offsets.

- n_starts:

  Number of diverse starting points for hybrid search.

- max_iter:

  Maximum refinement sweeps per start.

- line_points:

  Number of sampled points per chord.

- opt_tol:

  Numerical refinement tolerance (also absolute cost/desirability
  constraint tolerance).

- response_tol:

  Absolute tolerance for response bounds.

- compute_pareto:

  Compute finite-support response Pareto set; can be expensive.

## Details

Grid is the legacy default. Hybrid is heuristic; neither proves
continuous global optimality. Hard bounds constrain fitted means, not
probabilities. Zero desirability is not acceptable even when hard
constraints hold. Overlay is evaluated on finite support. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

A mix_multiopt object with composition, desirabilities, overlay,
optional cost, finite-support Pareto set and search diagnostics.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep = 2, seed = 23)
mf <- mix_multi_fit(c("quality", "stability"), d, sp, model = "scheffe_quadratic")
goals <- c(quality = "maximize", stability = "maximize")
settings <- list(quality = list(low = min(d$quality), high = max(d$quality)),
                 stability = list(low = min(d$stability), high = max(d$stability)))
mo <- mix_multiopt(mf, goals, settings, resolution = 8, random_candidates = 50)
mo$composition
#> A B C 
#> 0 0 1 
mo2 <- mix_multiopt(mf, goals, settings, response_weights = c(quality = 2, stability = 1),
                    resolution = 8, random_candidates = 50)
mo2$composition
#> A B C 
#> 0 0 1 
mo3 <- mix_multiopt(mf, goals, settings, constraints = list(quality = c(min = 4, max = 10)),
                    resolution = 8, random_candidates = 50)
mo3$overall
#> [1] 1
```
