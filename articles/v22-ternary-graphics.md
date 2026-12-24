# Feasible ternary contours and uncertainty

For three components with linear constraints, the feasible polygon is
partitioned into a fan of triangles and each triangle is subdivided.
Contour lines and filled bands interpolate the fitted scalar field
linearly within these triangles. The outline is exact up to
vertex-enumeration tolerance; the interpolated response is not exact for
nonlinear models. Increase the resolution and compare results. Curved or
lower-dimensional regions require `ternary_points` rather than
continuous contours.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C"),lower=.1,upper=.8)
d <- mix_design(sp,"simplex_lattice",degree=2)$data
d <- rbind(d,d)
set.seed(91)
d$y <- 4*d$A+6*d$B+8*d$C+5*d$A*d$B+rnorm(nrow(d),sd=.1)
f <- mix_fit("y",d,sp,"scheffe_quadratic")
mix_plot(f,"ternary_filled",resolution=10,show_design=TRUE,language="pt")
```

![](v22-ternary-graphics_files/figure-html/unnamed-chunk-1-1.png)

``` r

mix_plot(f,"mean_se",resolution=10)
```

![](v22-ternary-graphics_files/figure-html/unnamed-chunk-1-2.png)

The standard error and prediction_variance types show uncertainty of the
fitted mean on the linear predictor scale, not future-unit variation.
Supply named `process_values` and a constant `offset_value` when
applicable. Design points are displayed only at matching process
settings. Overlay and conformity maps retain their finite support and do
not interpolate probabilities or infer feasible areas between points.
See Cornell (2002), sections 1.2, 4.7–4.10 and 8.13 for the scientific
motivation; the triangular numerical implementation is an extension.
Examples in agronomy, food science and industrial chemistry are
available in `inst/examples/ternary-graphics-mixtures.R`.
