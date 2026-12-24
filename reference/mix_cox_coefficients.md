# Restricted Cox coefficients in original component coordinates

Maps the free Cox basis to the restricted representation of Cornell
(2002), section 6.7.

## Usage

``` r
mix_cox_coefficients(object)
```

## Arguments

- object:

  Full linear or quadratic Cox mixture fit without process or offset.

## Value

List with intercept, linear coefficients, symmetric quadratic matrix,
reference and constraint residuals. Coefficients are on the linear
predictor scale.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
fcox <- mix_fit("y", d, sp, model = "cox_quadratic", reference = c(.2, .3, .5))
mix_cox_coefficients(fcox)
#> $intercept
#> [1] 4.5
#> 
#> $linear
#>    A    B    C 
#> -1.5 -1.5  1.5 
#> 
#> $quadratic
#>    A  B  C
#> A -1 -1  1
#> B -1 -1  1
#> C  1  1 -1
#> 
#> $reference
#>   A   B   C 
#> 0.2 0.3 0.5 
#> 
#> $linear_constraint
#> [1] -5.551115e-17
#> 
#> $quadratic_constraint
#> A B C 
#> 0 0 0 
#> 
#> $scale
#> [1] "linear predictor"
#> 
```
