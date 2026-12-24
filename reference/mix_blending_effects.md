# Additive-departure contrasts for binary and ternary blends

Additive-departure contrasts for binary and ternary blends

## Usage

``` r
mix_blending_effects(object,anchors=NULL,max_order=3L,process_values=NULL,
    goal=c("maximize","minimize"),level=.95,adjust="holm",B=0L,
    method=c("parametric","residual","pairs"),seed=1L,workers=1L,min_success=.9)
```

## Arguments

- object:

  Independent Gaussian identity mixture fit.

- anchors:

  Numeric matrix or data frame with named component columns; rows are
  feasible reference blends with unique row names. Defaults to pure
  components, which must be feasible.

- max_order:

  Maximum subset size (2 or 3).

- process_values:

  Fixed named numeric process settings; defaults to observed medians.

- goal:

  Whether larger or smaller responses are desirable.

- level:

  Confidence level.

- adjust:

  P-value adjustment (default Holm).

- B:

  Number of bootstrap refits; zero disables bootstrap, otherwise at
  least 100.

- method:

  Bootstrap resampling method.

- seed:

  Bootstrap seed.

- workers:

  Number of bootstrap workers.

- min_success:

  Minimum success fraction for bootstrap intervals.

## Details

Equal-weight departures compare the predicted response at the barycenter
with the mean of the anchor predictions. A ternary additional departure
subtracts 4/9 of the sum of the three binary midpoint departures; it
isolates the cubic interaction at the centroid for a full Scheffe cubic
on pure anchors, but is a general contrast otherwise. Constant known
offsets cancel. Labels use Bonferroni simultaneous intervals, not the
sign alone. Inference is conditional on a fixed model and anchors.

## Value

List with contrast table, contrast matrix, anchors and optional shared
bootstrap results.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
mix_blending_effects(f)$table
#>     anchors order           contrast     estimate         se      lower
#> 1     A + B     2    total_departure 5.258613e-16 0.08802684 -0.1887988
#> 2     A + C     2    total_departure 1.000000e+00 0.08802684  0.8112012
#> 3     B + C     2    total_departure 1.000000e+00 0.08802684  0.8112012
#> 4 A + B + C     3    total_departure 8.888889e-01 0.07824608  0.7210677
#> 5 A + B + C     3 additional_ternary 0.000000e+00 0.00000000  0.0000000
#>       upper family_lower family_upper      p_value  p_adjusted          status
#> 1 0.1887988   -0.2521083    0.2521083 1.000000e+00 1.00000e+00              ok
#> 2 1.1887988    0.7478917    1.2521083 1.883632e-08 7.53453e-08              ok
#> 3 1.1887988    0.7478917    1.2521083 1.883632e-08 7.53453e-08              ok
#> 4 1.0567100    0.6647926    1.1129852 1.883632e-08 7.53453e-08              ok
#> 5 0.0000000    0.0000000    0.0000000           NA          NA structural_zero
#>          interpretation
#> 1          inconclusive
#> 2           synergistic
#> 3           synergistic
#> 4           synergistic
#> 5 structural_additivity
```
