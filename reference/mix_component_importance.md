# Directional component importance on feasible paths

Directional component importance on feasible paths

## Usage

``` r
mix_component_importance(object,type=c("cox","piepel"),reference=NULL,n=101L,
    process_values=NULL,offset_value=NULL,level=.95,adjust="holm",
    delta=1e-5,equivalence_margin=NULL)
```

## Arguments

- object:

  Independent Gaussian identity mixture fit.

- type:

  Cox or Piepel directions.

- reference:

  Feasible reference composition.

- n:

  Number of grid points per path.

- process_values:

  Fixed named process settings.

- offset_value:

  Known constant offset, required for offset models.

- level:

  Confidence level.

- adjust:

  P-value adjustment method.

- delta:

  Finite-difference step.

- equivalence_margin:

  Optional positive common threshold for absolute local slopes; TOST
  with adjusted p-values.

## Details

RMS is the square root of the trapezoidal mean squared departure along a
feasible path. Normalized scores are descriptive relative path
sensitivity, not variance shares or causal effects. The joint F test
uses independent contrast rows only. Local equivalence does not justify
removing a component globally.

## Value

List with importance table, slope contrasts, joint test and traces.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
mix_component_importance(f, n = 21)$table
#>   component span       rms response_range endpoint_effect path_status     slope
#> 1         A    1 0.8674416           2.50            -2.5          ok -2.166667
#> 2         B    1 0.8674416           2.50            -2.5          ok -2.166667
#> 3         C    1 0.9595954           3.06             3.0          ok  4.333333
#>          se     lower     upper family_lower family_upper      p_value
#> 1 0.1123724 -2.407681 -1.925652    -2.472067    -1.861266 1.765213e-11
#> 2 0.1123724 -2.407681 -1.925652    -2.472067    -1.861266 1.765213e-11
#> 3 0.1123724  4.092319  4.574348     4.027933     4.638734 1.291340e-15
#>     p_adjusted status relative_importance rank
#> 1 3.530426e-11     ok            0.321933    2
#> 2 3.530426e-11     ok            0.321933    3
#> 3 3.874020e-15     ok            0.356134    1
```
