# Fit a mixture-amount polynomial

Fit a crossed mixture-amount polynomial following the structure of
Cornell (2002), section 7.9. Amounts are in supplied units. Zero-dose
controls require a separate model.

## Usage

``` r
mix_fit_amount(response, data, spec=NULL, amount=".amount",
               model="scheffe_quadratic", order=2L, ...)
```

## Arguments

- response:

  Response column name.

- data:

  Data frame or mixture design.

- spec:

  Mixture specification.

- amount:

  Positive total amount column.

- model:

  Mixture basis.

- order:

  Amount polynomial degree, 1 or 2.

- ...:

  Additional arguments to mix_fit.

## Value

A mix_fit object with amount metadata.

## Examples

``` r
sp <- mix_spec(c("A", "B"))
d <- expand.grid(A = seq(0, 1, length.out = 5), amount = c(1, 2, 3), rep = 1:2)
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B + amount*(A + 2*B)) +
  ifelse(d$rep == 1, -.1, .1)
f <- mix_fit_amount("y", d, sp, amount = "amount", order = 1)
coef(f)
#>               A               B             A:B     proc:amount   A*proc:amount 
#>    2.000000e+00    4.000000e+00    3.000000e+00    2.000000e+00   -1.000000e+00 
#> A:B*proc:amount 
#>   -1.964742e-15 
```
