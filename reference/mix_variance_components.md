# Extract mixed-model variance components

Extract variance and covariance components, residual scale, convergence
and singularity diagnostics from lme4.

## Usage

``` r
mix_variance_components(object)
```

## Arguments

- object:

  A mix_fit_mixed object.

## Value

A list.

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
  mix_variance_components(f)$components
}
#>           grp        var1 var2       vcov     sdcor
#> 1 .whole_plot (Intercept) <NA> 0.26124084 0.5111173
#> 2      .block (Intercept) <NA> 0.41659413 0.6454410
#> 3    Residual        <NA> <NA> 0.02833023 0.1683159
```
