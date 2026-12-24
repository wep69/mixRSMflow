# Add independently replicated runs and check compositions

Add independent experimental units and explicitly labelled check points
to a pure-mixture design.

## Usage

``` r
mix_design_runs(design, replicates = 1L, check_points = NULL,
                check_replicates = 1L, randomize = TRUE, seed = 1L)
```

## Arguments

- design:

  Unblocked pure-mixture design.

- replicates:

  Independent runs per original design row.

- check_points:

  Optional new feasible compositions.

- check_replicates:

  Runs per check composition.

- randomize:

  Randomize all run positions.

- seed:

  Randomization seed.

## Details

Check points are not automatically excluded from fitting. Use explicit
subsets for external checks. Blocked and mixture-process designs are
unsupported.

## Value

Mixture design with point, replicate, role and run identifiers.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 2)
mix_design_runs(d, 2, c(A = 1/3, B = 1/3, C = 1/3))
#> <mix_design> simplex_lattice_runs 
#>  Runs: 13 
#>  Components: A, B, C 
#>          A         B         C .point .replicate  .role .run
#>  0.5000000 0.5000000 0.0000000      5          1 design    1
#>  0.0000000 0.5000000 0.5000000      2          2 design    2
#>  0.5000000 0.0000000 0.5000000      4          1 design    3
#>  0.0000000 0.0000000 1.0000000      1          1 design    4
#>  0.0000000 0.0000000 1.0000000      1          2 design    5
#>  0.0000000 1.0000000 0.0000000      3          1 design    6
#>  1.0000000 0.0000000 0.0000000      6          1 design    7
#>  0.0000000 0.5000000 0.5000000      2          1 design    8
#>  0.3333333 0.3333333 0.3333333      7          1  check    9
#>  0.0000000 1.0000000 0.0000000      3          2 design   10
```
