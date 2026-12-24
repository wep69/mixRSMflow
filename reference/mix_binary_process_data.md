# Evaluate a binary mixture-process or mixture-amount grid

Evaluate a fitted model on the Cartesian product of a feasible
one-dimensional composition segment and a numeric process range.

## Usage

``` r
mix_binary_process_data(object, process = NULL, resolution = 51L,
  process_resolution = 31L, component = NULL, process_range = NULL,
  process_levels = NULL, process_values = NULL, offset_value = NULL,
  quantity = c("response", "mean_se", "prediction_variance", "desirability", "overlay"),
  level = .95)
```

## Arguments

- object:

  A `mix_fit` or `mix_multiopt`.

- process:

  Numeric process variable to vary; defaults to the sole variable or
  amount column.

- resolution:

  Number of composition points (2 to 301).

- process_resolution:

  Number of process points (2 to 301).

- component:

  Focal varying component in original units.

- process_range:

  Optional increasing endpoints inside common observed ranges.

- process_levels:

  Optional strictly increasing numeric levels, replacing the regular
  grid.

- process_values:

  Named fixed settings for every other process variable. Defaults to
  medians or stored settings.

- offset_value:

  Fixed offset for a single response, when required.

- quantity:

  Response, mean standard error, mean variance, desirability or overlay.

- level:

  Pointwise confidence level used in uncertainty calculations.

## Details

The composition region must be a nondegenerate polytope segment.
Predictions use original composition units. Process ranges are marginal;
joint observed support and joint composition-process constraints are not
guaranteed. Multiresponse maps use stored response criteria, costs,
budget and desirability settings; a varied amount updates costs. Overlay
is nominal and displayed at evaluated nodes only. Mean uncertainty uses
the linear predictor scale, not future-observation variance.

## Value

List with grid, original newdata, path, process settings, observed data
and multiresponse prediction, desirability and pass matrices where
applicable.

## See also

`mix_plot`, `mix_fit_amount`, `mix_multiopt`

## Examples

``` r
sp <- mix_spec(c("A", "B"))
d <- expand.grid(A = seq(0, 1, length.out = 5), amount = c(1, 2, 3), rep = 1:2)
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B + amount*(A + 2*B)) +
  ifelse(d$rep == 1, -.1, .1)
f <- mix_fit("y", d, sp, process = "amount", mixture_process = TRUE)
mix_binary_process_data(f, process = "amount", resolution = 11,
  process_resolution = 5)$grid
#>     .x  .z .prediction .value
#> 1  0.0 1.0        6.00   6.00
#> 2  0.1 1.0        5.97   5.97
#> 3  0.2 1.0        5.88   5.88
#> 4  0.3 1.0        5.73   5.73
#> 5  0.4 1.0        5.52   5.52
#> 6  0.5 1.0        5.25   5.25
#> 7  0.6 1.0        4.92   4.92
#> 8  0.7 1.0        4.53   4.53
#> 9  0.8 1.0        4.08   4.08
#> 10 0.9 1.0        3.57   3.57
#> 11 1.0 1.0        3.00   3.00
#> 12 0.0 1.5        7.00   7.00
#> 13 0.1 1.5        6.92   6.92
#> 14 0.2 1.5        6.78   6.78
#> 15 0.3 1.5        6.58   6.58
#> 16 0.4 1.5        6.32   6.32
#> 17 0.5 1.5        6.00   6.00
#> 18 0.6 1.5        5.62   5.62
#> 19 0.7 1.5        5.18   5.18
#> 20 0.8 1.5        4.68   4.68
#> 21 0.9 1.5        4.12   4.12
#> 22 1.0 1.5        3.50   3.50
#> 23 0.0 2.0        8.00   8.00
#> 24 0.1 2.0        7.87   7.87
#> 25 0.2 2.0        7.68   7.68
#> 26 0.3 2.0        7.43   7.43
#> 27 0.4 2.0        7.12   7.12
#> 28 0.5 2.0        6.75   6.75
#> 29 0.6 2.0        6.32   6.32
#> 30 0.7 2.0        5.83   5.83
#> 31 0.8 2.0        5.28   5.28
#> 32 0.9 2.0        4.67   4.67
#> 33 1.0 2.0        4.00   4.00
#> 34 0.0 2.5        9.00   9.00
#> 35 0.1 2.5        8.82   8.82
#> 36 0.2 2.5        8.58   8.58
#> 37 0.3 2.5        8.28   8.28
#> 38 0.4 2.5        7.92   7.92
#> 39 0.5 2.5        7.50   7.50
#> 40 0.6 2.5        7.02   7.02
#> 41 0.7 2.5        6.48   6.48
#> 42 0.8 2.5        5.88   5.88
#> 43 0.9 2.5        5.22   5.22
#> 44 1.0 2.5        4.50   4.50
#> 45 0.0 3.0       10.00  10.00
#> 46 0.1 3.0        9.77   9.77
#> 47 0.2 3.0        9.48   9.48
#> 48 0.3 3.0        9.13   9.13
#> 49 0.4 3.0        8.72   8.72
#> 50 0.5 3.0        8.25   8.25
#> 51 0.6 3.0        7.72   7.72
#> 52 0.7 3.0        7.13   7.13
#> 53 0.8 3.0        6.48   6.48
#> 54 0.9 3.0        5.77   5.77
#> 55 1.0 3.0        5.00   5.00
```
