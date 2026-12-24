# Component-effect biplot following Cornell

Component-effect biplot following Cornell

## Usage

``` r
mix_effect_biplot(object, reference=NULL, directions=NULL,
                  language=c("en","pt"), plot=TRUE)
```

## Arguments

- object:

  A mix_multi_fit with complete unweighted Gaussian linear Scheffe
  models.

- reference:

  Feasible common reference composition.

- directions:

  Named maximize/minimize response directions.

- language:

  en or pt.

- plot:

  Return a ggplot as well.

## Details

Uses observed centered Euclidean norms, Cox endpoint contrasts and GH
factorization, Cornell (2002), sections 8.11 and 8.12. Rank-one matrices
are displayed with zero second axis. Not a PCA of candidate predictions.

## Value

A list with standardized component effects, GH markers, reconstruction,
rank, retained squared norm, and optional plot.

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
mix_effect_biplot(mf, plot = FALSE)$effects
#>            y          z
#> A -0.3159717  0.6328494
#> B -0.3159717 -0.1265699
#> C  0.6319433 -0.5062795
```
