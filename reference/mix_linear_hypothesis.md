# Test and evaluate linear restrictions on mixture coefficients

Joint F test, restricted estimates and optional plug-in integrated mean
square error comparison following Cornell (2002), section 5.5.

## Usage

``` r
mix_linear_hypothesis(object, C, rhs = 0, integration = NULL, integration_weights = NULL)
```

## Arguments

- object:

  Full rank Gaussian identity mixture fit with positive residual
  variance.

- C:

  Numeric full row rank contrast matrix, in fitted coefficient order or
  with matching column names.

- rhs:

  Hypothesized values; scalar recycled.

- integration:

  Optional data frame of evaluation settings.

- integration_weights:

  Optional nonnegative integration weights.

## Details

The IMSE calculation assumes the unrestricted model is correctly
specified. Estimated squared bias is a plug-in quantity, not
independently validated risk.

## Value

List with test, coefficients, covariance, contrast, rhs and optional
IMSE table.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
C <- matrix(as.numeric(names(coef(f)) == "A:B"), nrow = 1)
mix_linear_hypothesis(f, C)$test
#>              F df1 df2 p_value
#> 1 7.099575e-29   1  14       1
```
