# Spatial mixture surfaces, isosurfaces and slices

For a convex polytope, the triangular mesh or tetrahedral mesh stays
inside the composition constraints. Tetrahedral coordinates describe
composition only; scalar values are encoded separately. The volume fan
uses boundary faces and the mean of extreme vertices, with up to three
midpoint subdivisions. Marching tetrahedra interpolates levels inside
cells; these surfaces approximate nonlinear models. Cells constant at
the requested level are counted and omitted. A triangle fan is used for
a slice with exactly three free components; fixed components and the
remaining total enter predictions in original units. Ternary display
coordinates are relative to that remaining total.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C","D"), lower=.1)
d <- mix_design(sp,"simplex_lattice",degree=2)$data; d <- rbind(d,d)
set.seed(92)
d$y <- 4*d$A+6*d$B+8*d$C+10*d$D+3*d$A*d$B+rnorm(nrow(d),sd=.1)
f <- mix_fit("y",d,sp,"scheffe_quadratic")
m <- mix_spatial_mesh(f,subdivisions=1)
mix_plot(m,"tetrahedron_points",engine="base")
```

![](v23-spatial-graphics_files/figure-html/unnamed-chunk-1-1.png)

``` r

iso <- mix_isosurface(m,mean(range(m$values)))
mix_plot(iso,engine="base",views=1)
```

![](v23-spatial-graphics_files/figure-html/unnamed-chunk-1-2.png)

``` r

sl <- mix_spatial_mesh(f,fixed=c(D=.2),resolution=5)
mix_plot(sl,"slice_ternary")
```

![](v23-spatial-graphics_files/figure-html/unnamed-chunk-1-3.png)

``` r

mix_plot(sl,"wireframe",engine="base",views=1)
```

![](v23-spatial-graphics_files/figure-html/unnamed-chunk-1-4.png)

Use `quantity="mean_se"` or `"prediction_variance"` for link-scale mean
uncertainty; `mix_multiopt` objects support nominal `"desirability"`
only. Nominal desirability is not a hard-feasibility or probability map.
`engine="plotly"` is optional and requires the plotly package. Static
base views normalize the vertical response range, annotate the range,
and can be exported to PDF or SVG; raster output also supports PNG and
TIFF. Tetrahedral coordinates keep equal spatial scale. Curved regions
and degenerate volumes are not supported. Inspect sensitivity to
refinement before reporting a nonlinear isosurface. Cornell (2002),
sections 1.1 and 1.2, motivate simplex geometry and response surfaces;
the numerical meshing and extraction are extensions. See
`inst/examples/spatial-graphics-mixtures.R` for simulated agronomy, food
science and industrial chemistry examples.
