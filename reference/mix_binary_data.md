# Evaluate a feasible one-dimensional mixture path

Evaluate response predictions and covariance-aware contrasts on a
feasible line in original composition coordinates.

## Usage

``` r
mix_binary_data(object, resolution = 101L, component = NULL,
  interval = c("none", "confidence", "prediction"), level = 0.95,
  process_values = NULL, offset_value = NULL,
  contrast = c("none", "additive", "reference"), reference = NULL)
```

## Arguments

- object:

  A classical or generalized `mix_fit`, or a `mix_design`.

- resolution:

  Number of equally spaced path points (2 to 10001); a singleton returns
  one.

- component:

  Focal varying component; defaults to the first varying component.

- interval:

  Prediction interval type: none, confidence or prediction.

- level:

  Pointwise confidence level.

- process_values:

  Fixed named process settings; defaults to observed medians.

- offset_value:

  Known constant offset required for offset fits.

- contrast:

  none, additive (departure from feasible endpoint chord), or reference
  (difference from reference composition).

- reference:

  Focal component value in original units; defaults to midpoint.

## Details

Linear constraints must define a segment or singleton. Confidence and
prediction intervals use `mix_predict`; prediction intervals require
unweighted independent Gaussian observations. Contrasts require Gaussian
identity models and use the fitted coefficient covariance; all intervals
are pointwise. Endpoint additivity refers to feasible anchors, not
necessarily pure ingredients. Process and offset are fixed when
predicting. Only matching observations are overlaid on response curves.
Residual plots use all observed rows. SE and variance refer to the
linear predictor scale.

## Value

List with original compositions, plotting data, observations, geometry
and settings.

## See also

`mix_plot`, `mix_predict`, `mix_blending_effects`

## Examples

``` r
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
mix_binary_data(f, resolution = 21, interval = "confidence")$grid
#>      .x .prediction   .lower   .upper        .se   .variance
#> 1  0.00      4.0000 3.811919 4.188081 0.07953949 0.006326531
#> 2  0.05      4.0425 3.883395 4.201605 0.06728556 0.004527347
#> 3  0.10      4.0700 3.931773 4.208227 0.05845633 0.003417143
#> 4  0.15      4.0825 3.956721 4.208279 0.05319199 0.002829388
#> 5  0.20      4.0800 3.959031 4.200969 0.05115802 0.002617143
#> 6  0.25      4.0625 3.940703 4.184297 0.05150788 0.002653061
#> 7  0.30      4.0300 3.904221 4.155779 0.05319199 0.002829388
#> 8  0.35      3.9825 3.851739 4.113261 0.05529882 0.003057959
#> 9  0.40      3.9200 3.784777 4.055223 0.05718570 0.003270204
#> 10 0.45      3.8425 3.704273 3.980727 0.05845633 0.003417143
#> 11 0.50      3.7500 3.610720 3.889280 0.05890151 0.003469388
#> 12 0.55      3.6425 3.504273 3.780727 0.05845633 0.003417143
#> 13 0.60      3.5200 3.384777 3.655223 0.05718570 0.003270204
#> 14 0.65      3.3825 3.251739 3.513261 0.05529882 0.003057959
#> 15 0.70      3.2300 3.104221 3.355779 0.05319199 0.002829388
#> 16 0.75      3.0625 2.940703 3.184297 0.05150788 0.002653061
#> 17 0.80      2.8800 2.759031 3.000969 0.05115802 0.002617143
#> 18 0.85      2.6825 2.556721 2.808279 0.05319199 0.002829388
#> 19 0.90      2.4700 2.331773 2.608227 0.05845633 0.003417143
#> 20 0.95      2.2425 2.083395 2.401605 0.06728556 0.004527347
#> 21 1.00      2.0000 1.811919 2.188081 0.07953949 0.006326531
```
