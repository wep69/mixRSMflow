# Enumerate faces of a constrained mixture polytope

Intersects sets of vertices on supporting inequalities and removes
duplicate sets. Includes the full region and vertices.

## Usage

``` r
mix_faces(spec, dimensions = NULL, max_faces = 50000L,
          max_combinations = 250000L)
```

## Arguments

- spec:

  Polytope mixture specification.

- dimensions:

  Optional nonnegative integer dimensions to return.

- max_faces:

  Maximum number of distinct face sets to enumerate.

- max_combinations:

  Maximum active sets for vertex enumeration.

## Details

Centroids are arithmetic means of face vertices, not necessarily
uniform-volume centroids. Enumeration may grow exponentially. Curved
regions are unsupported.

## Value

List of vertices, face index table, vertex index sets, aligned centroid
table and affine dimension.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
mix_faces(sp, dimensions = 1)$centroids
#>     A   B   C
#> 1 0.0 0.5 0.5
#> 2 0.5 0.0 0.5
#> 3 0.5 0.5 0.0
```
