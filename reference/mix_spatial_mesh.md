# Build explicit spatial meshes for mixture response visualization

Construct a mesh with explicit triangular or tetrahedral connectivity on
a convex feasible polytope.

## Usage

``` r
mix_spatial_mesh(object, quantity=c("response","mean_se",
                                    "prediction_variance","desirability"),
  resolution=12L, subdivisions=1L, fixed=NULL, process_values=NULL, offset_value=NULL)
```

## Arguments

- object:

  A fitted mixture model or multiresponse optimum.

- quantity:

  Response, mean standard error or variance on the linear predictor
  scale, or nominal desirability.

- resolution:

  Triangular resolution per fan triangle.

- subdivisions:

  Midpoint refinement depth from zero to three.

- fixed:

  Named fixed proportions leaving exactly three free components.

- process_values,offset_value:

  Fixed prediction settings for a single-response model.

## Details

The full-dimensional tetrahedral mesh uses a fan from the mean of the
extreme vertices and optional midpoint refinements. Slices use original
composition units for prediction and normalize only display coordinates.
Desirability is nominal, not a map of hard feasibility. Curved and
degenerate regions are unsupported.

## Value

A mix_spatial_mesh list of nodes, coordinates, scalar values,
connectivity, boundary and specification.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
mix_spatial_mesh(f, resolution = 3)$nodes
#>            A         B         C
#> 1  0.3333333 0.3333333 0.3333333
#> 2  0.2222222 0.5555556 0.2222222
#> 3  0.1111111 0.7777778 0.1111111
#> 4  0.0000000 1.0000000 0.0000000
#> 5  0.5555556 0.2222222 0.2222222
#> 6  0.4444444 0.4444444 0.1111111
#> 7  0.3333333 0.6666667 0.0000000
#> 8  0.7777778 0.1111111 0.1111111
#> 9  0.6666667 0.3333333 0.0000000
#> 10 1.0000000 0.0000000 0.0000000
#> 11 0.3333333 0.3333333 0.3333333
#> 12 0.5555556 0.2222222 0.2222222
#> 13 0.7777778 0.1111111 0.1111111
#> 14 1.0000000 0.0000000 0.0000000
#> 15 0.2222222 0.2222222 0.5555556
#> 16 0.4444444 0.1111111 0.4444444
#> 17 0.6666667 0.0000000 0.3333333
#> 18 0.1111111 0.1111111 0.7777778
#> 19 0.3333333 0.0000000 0.6666667
#> 20 0.0000000 0.0000000 1.0000000
#> 21 0.3333333 0.3333333 0.3333333
#> 22 0.2222222 0.2222222 0.5555556
#> 23 0.1111111 0.1111111 0.7777778
#> 24 0.0000000 0.0000000 1.0000000
#> 25 0.2222222 0.5555556 0.2222222
#> 26 0.1111111 0.4444444 0.4444444
#> 27 0.0000000 0.3333333 0.6666667
#> 28 0.1111111 0.7777778 0.1111111
#> 29 0.0000000 0.6666667 0.3333333
#> 30 0.0000000 1.0000000 0.0000000
```
