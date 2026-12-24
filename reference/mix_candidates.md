# Generate feasible candidates in a mixture polytope

Generate candidates using vertices, center-to-vertex segments, mapped
classical lattice, optional face averages and hit-and-run in the affine
hull.

## Usage

``` r
mix_candidates(spec, resolution = 12L, random_n = 0L,
               face_dimensions = NULL, burnin = 100L, thin = 5L,
               seed = 1L, max_candidates = 1000000L)
```

## Arguments

- spec:

  Polytope mixture specification.

- resolution:

  Positive integer number of subdivisions.

- random_n:

  Number of hit-and-run draws.

- face_dimensions:

  Optional dimensions of faces whose vertex averages are included.

- burnin:

  Number of discarded transitions.

- thin:

  Transitions between saved draws.

- seed:

  Random seed; caller RNG state is restored.

- max_candidates:

  Allocation limit before deduplication.

## Details

Random draws are correlated and only approximately uniform after
burn-in. The combined set is not a uniform integration sample. Lattice
inclusion is subject to the allocation limit.

## Value

Data frame of unique feasible mixtures with candidate metadata.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"), lower = c(.2, 0, 0), upper = c(.2, 1, 1))
mix_candidates(sp, resolution = 4, random_n = 10)
#>      A          B          C
#> 1  0.2 0.40000000 0.40000000
#> 2  0.2 0.30000000 0.50000000
#> 3  0.2 0.50000000 0.30000000
#> 4  0.2 0.20000000 0.60000000
#> 5  0.2 0.60000000 0.20000000
#> 6  0.2 0.10000000 0.70000000
#> 7  0.2 0.70000000 0.10000000
#> 8  0.2 0.00000000 0.80000000
#> 9  0.2 0.80000000 0.00000000
#> 10 0.2 0.21376967 0.58623033
#> 11 0.2 0.60972122 0.19027878
#> 12 0.2 0.54093124 0.25906876
#> 13 0.2 0.42245542 0.37754458
#> 14 0.2 0.17745100 0.62254900
#> 15 0.2 0.77064961 0.02935039
#> 16 0.2 0.75495764 0.04504236
#> 17 0.2 0.14176536 0.65823464
#> 18 0.2 0.71595989 0.08404011
#> 19 0.2 0.05602614 0.74397386
```
