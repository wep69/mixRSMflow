# Unified static and interactive plotting for mixture workflows

Unified static and interactive plotting for mixture workflows

## Usage

``` r
mix_plot(object,type=NULL,engine=c("ggplot2","base","plotly"),resolution=30L,views=2L,
                     file=NULL,width=7,height=6,dpi=300,...)
```

## Arguments

- object:

  A \`mix_fit\`, \`mix_design\`, \`mix_design_evaluation\`,
  \`mix_optimum\`, \`mix_optimum_ci\`, \`mix_effect\`,
  \`mix_bootstrap\`, \`mix_trace_bootstrap\`, \`mix_conformity\`,
  \`mix_spatial_mesh\`, \`mix_biplot\`, \`mix_effect_biplot\`, or
  \`mix_multiopt\` object.

- type:

  Plot type. Common choices include \`design\`, \`surface3d\`,
  \`wireframe\`, \`tetrahedron_points\`, \`isosurface\`, \`slice3d\`,
  \`slice_ternary\`, \`ternary_contour\`, \`ternary_filled\`,
  \`ternary_points\`, \`heatmap\`, \`residuals\`, \`qq\`, \`leverage\`,
  \`fds\`, \`vdg\`, \`component_trace\`, \`optimum\`, \`optimum_ci\`,
  \`desirability\`, \`overlay\`, \`pareto\`, \`bootstrap_coefficients\`,
  and \`bootstrap_trace\`. Binary types: binary_design, binary_response,
  binary_confidence, binary_prediction, binary_blending,
  binary_comparison, binary_mean_se, binary_variance, binary_residuals,
  binary_effect. Comparison takes a list of fits. Binary decision types:
  binary_optimum, binary_cost, binary_near_optimum, binary_bootstrap,
  binary_optimum_density, binary_desirability, binary_overlay,
  binary_conformity, binary_pareto, binary_stability. Binary process
  types: binary_process_contour, binary_process_surface,
  binary_process_wireframe, binary_process_profiles,
  binary_amount_surface, binary_process_overlay,
  binary_process_desirability, binary_process_uncertainty.

- engine:

  \`ggplot2\`, \`base\`, or \`plotly\`.

- resolution:

  Surface/grid resolution.

- views:

  Number of views for Cornell-style static 3D wireframes.

- file:

  Optional PDF/SVG/PNG/TIFF or interactive HTML output path. Base 3D
  PDF/SVG output is vector.

- width:

  Device size in inches.

- height:

  Device size in inches.

- dpi:

  Raster resolution.

- ...:

  Additional arguments. For HTML export, selfcontained defaults to
  FALSE. Spatial options: quantity, fixed, subdivisions, iso_level,
  azimuth, elevation, wireframe, main. Ternary options: language (en or
  pt), bins, level, process_values, offset_value, show_design, and
  show_region for design maps. Contours require a two-dimensional
  polytope and use piecewise-linear triangular interpolation; use
  ternary_points for curved or degenerate regions. mean_se and
  prediction_variance use the linear predictor scale. For conformity
  maps, use type mean_probability, future_probability, mean_se,
  future_sd, near_optimum_frequency, pareto_frequency or
  optimum_frequency. Supply response for marginal maps and uncertainty.
  Binary options: component, reference (focal value), secondary_axis,
  show_design, process_values, offset_value, level, language. See
  `mix_binary_data`. Binary process options: process, process_range,
  process_levels, process_resolution, process_values, offset_value,
  quantity; see `mix_binary_process_data`. Decision options: spec,
  response, quantity, include_cost, distribution (histogram or ecdf),
  bins. See `mix_binary_decision_data`.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

A plot object when applicable, otherwise the plotted data invisibly.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 25)
fit <- mix_fit("response", d, sp)
mix_plot(fit, type = "ternary_contour", resolution = 15)

mix_plot(fit, type = "ternary_filled", resolution = 10)

mix_plot(fit, type = "residuals")
```
