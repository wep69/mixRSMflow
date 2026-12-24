# Cornell componentwise symmetric-simplex transformation

Implements equations 4.66–4.70 of Cornell (2002), section 4.12. No
silent clipping or projection is performed.

## Usage

``` r
mix_symmetric_transform(z, spec, restricted,
  infeasible = c("error", "drop", "report"))
```

## Arguments

- z:

  Matrix, data frame or vector of unit-sum design coordinates.

- spec:

  Mixture specification.

- restricted:

  Names of a nonempty proper subset mapped to component bounds.

- infeasible:

  Policy: error, drop or report raw rows with flags.

## Value

List containing mapped data, row diagnostics, design-coordinate bounds
and restricted component names.

## Examples

``` r
sp <- mix_spec(c("A","B","C"), lower=c(.1,.2,0), upper=c(.6,.8,.7))
z <- rbind(c(.75,.125,.125), c(.5,.5,0), c(0,.5,.5))
mix_symmetric_transform(z, sp, c("A","B"), infeasible="report")
#> $data
#>           A   B   C
#> 1 0.6000000 0.3 0.1
#> 2 0.4333333 0.6  NA
#> 3 0.1000000 0.6 0.3
#> 
#> $diagnostics
#>   input_row feasible                   reason
#> 1         1     TRUE                       ok
#> 2         2    FALSE undefined_residual_ratio
#> 3         3     TRUE                       ok
#> 
#> $B
#> [1] 0
#> 
#> $B_prime
#> [1] 0.75
#> 
#> $restricted
#> [1] "A" "B"
#> 
```
