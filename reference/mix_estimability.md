# Assess estimability before conducting a mixture experiment

Diagnose numerical rank and whether all model coefficients are jointly
estimable.

## Usage

``` r
mix_estimability(design, spec = NULL, model = "scheffe_quadratic",
                 process = NULL, process_order = 2L, mixture_process = FALSE,
                 tol = 1e-9)
```

## Arguments

- design:

  Mixture design or data frame.

- spec:

  Mixture specification for data-frame input.

- model:

  Model basis name.

- process:

  Numeric process variable names.

- process_order:

  Process polynomial order.

- mixture_process:

  Include mixture-process interaction terms.

- tol:

  Relative rank threshold on column-scaled singular values.

## Value

List containing rank, parameter and run counts, full rank flag, residual
degrees of freedom, scaled condition number and singular values.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
mix_estimability(mix_design(sp, "simplex_lattice", degree = 2))
#> $rank
#> [1] 6
#> 
#> $p
#> [1] 6
#> 
#> $n
#> [1] 6
#> 
#> $full_rank
#> [1] TRUE
#> 
#> $residual_df
#> [1] 0
#> 
#> $condition_scaled
#> [1] 2.44949
#> 
#> $singular_values
#> [1] 1.4142136 1.1547005 1.1547005 0.7071068 0.7071068 0.5773503
#> 
#> $tol
#> [1] 1e-09
#> 
```
