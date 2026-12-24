# 09B: Spatial graphics and fixed-component slices

Version 0.10.0.9002. Baseline: 0.10.0.9001 (09A). The Cornell PDF
previously provided, chapter 1 sections 1.1 and 1.2 (pp. 5–11),
motivates the simplex/tetrahedron and response-height representation.
The meshing and marching-tetrahedra algorithms are package extensions,
not methods claimed from Cornell.

## Changes

- [`mix_spatial_mesh()`](https://wep69.github.io/mixRSMflow/reference/mix_spatial_mesh.md)
  returns full original compositions, scalar values and explicit
  triangular or tetrahedral connectivity. A three-component convex
  polygon uses the 09A fan mesh; a four-component convex polytope uses
  its boundary facets and the mean of extreme vertices, with midpoint
  eight-way subdivisions. Maximum depth 3, maximum 50,000 tetrahedra.
  Nodes can repeat at seams; no global welding or manifold certificate.
- [`mix_isosurface()`](https://wep69.github.io/mixRSMflow/reference/mix_isosurface.md)
  interpolates scalar levels within tetrahedra, triangulates planar
  intersections, omits and counts level-constant volume cells, and
  deduplicates coincident triangles by relative coordinates rounded to
  12 decimal places. It is not exact for nonlinear fitted fields. Very
  small features can be lost by tolerances.
- [`mix_plot()`](https://wep69.github.io/mixRSMflow/reference/mix_plot.md)
  now supports `surface3d`, `wireframe`, `tetrahedron_points`,
  `isosurface`, `slice3d`, `slice_ternary`. Explicit connectivity
  replaces inferred edges/Delaunay. Static `surface3d` draws filled
  triangles by default; use `wireframe` or `wireframe=TRUE` for the old
  visual style. Static projections normalize response height only and
  mark the original range. Tetrahedral positions encode composition, not
  response height. Tetrahedron frame vertices indicate reference
  components, not observed or feasible pure responses. Static rendering
  uses depth sorting, not exact hidden-surface removal. Plotly remains
  optional; interactive file export not implemented in this step.
- Slices leave exactly three free components. Bounds and linear
  inequalities are restricted after subtracting fixed contributions.
  Coordinates are normalized only for display. Predicted responses use
  original proportions. Curved or degenerate volumes and slices are
  rejected. Mean uncertainty is on link scale; multiresponse quantity is
  nominal desirability, not hard feasibility or probability. Prediction
  settings are retained. Independent tests do not constitute R
  execution.

## Evidence and validation

`python tools/spatial_graphics_benchmark_09B.py` executed: 46/46 checks,
three regions, three refinement depths, linear level-set area against
analytic or independent hull reference. The three static Python audits
passed. R/Rscript unavailable; all new testthat tests, Plotly rendering,
static figure appearance and vignette execution are NOT_RUN. Run the
Windows validator and inspect PDF/SVG and Plotly rendering. No claim of
continuous nonlinear level-set exactness or visual equivalence to
rsmFlow. SCIENTIFIC_PACKAGE_BUILDER was not executed directly.

Examples are simulated in agronomy (substrates), food science (four
flours), industrial chemistry (resin, pigment, filler, additive). See
`inst/examples/spatial-graphics-mixtures.R` and
`vignettes/v23-spatial-graphics.Rmd`.
