# Compute interpretable component effects and trace paths

Compute interpretable component effects and trace paths

## Usage

``` r
mix_effects(object,type=c("cox","piepel","component_trace","substitution","directional"),
                        component=NULL,reference=NULL,n=101L,from_component=NULL,
                        to_component=NULL,
                        direction=NULL,delta=1e-4,process_values=NULL,
                        level=0.95,offset_value=NULL)
```

## Arguments

- process_values:

  Named process settings; defaults to fitted medians.

- level:

  Pointwise confidence level.

- offset_value:

  Constant offset for offset models.

- object:

  A \`mix_fit\` object.

- type:

  Effect type: \`cox\`, \`piepel\`, \`component_trace\`,
  \`substitution\`, or \`directional\`.

- component:

  Focal component name.

- reference:

  Reference composition; defaults to the fitted specification center.

- n:

  Number of trace points.

- from_component:

  Component to decrease for substitution effects.

- to_component:

  Component to increase for substitution effects.

- direction:

  Optional custom direction vector for \`directional\`.

- delta:

  Small step used to report a local numerical slope.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

A \`mix_effect\` list with path, predictions, and local slope.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and
[`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md).

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 17)
fit <- mix_fit("response", d, sp)
e <- mix_effects(fit, type = "cox", component = "A", n = 21)
head(e$path)
#>      A     B     C .prediction   .se_link   .lower   .upper      .delta
#> 1 0.00 0.500 0.500    6.853833 0.06580526 6.712695 6.994971 -0.33333333
#> 2 0.05 0.475 0.475    6.763298 0.05674900 6.641583 6.885012 -0.28333333
#> 3 0.10 0.450 0.450    6.670615 0.04960604 6.564221 6.777010 -0.23333333
#> 4 0.15 0.425 0.425    6.575786 0.04440350 6.480550 6.671022 -0.18333333
#> 5 0.20 0.400 0.400    6.478808 0.04102930 6.390809 6.566808 -0.13333333
#> 6 0.25 0.375 0.375    6.379684 0.03919168 6.295626 6.463742 -0.08333333
#>   .effect_link .effect_se .effect_lower .effect_upper .effect_response
#> 1    0.6441284 0.06196632     0.5112239     0.7770330        0.6441284
#> 2    0.5535934 0.04957531     0.4472649     0.6599218        0.5535934
#> 3    0.4609109 0.03833975     0.3786804     0.5431415        0.4609109
#> 4    0.3660811 0.02822955     0.3055348     0.4266275        0.3660811
#> 5    0.2691040 0.01920534     0.2279126     0.3102953        0.2691040
#> 6    0.1699795 0.01121523     0.1459252     0.1940337        0.1699795
e2 <- mix_effects(fit, type = "piepel", component = "B", n = 21)
e2$local_slope
#> [1] 1.653513
mix_effects(fit, type = "substitution", from_component = "A", to_component = "B", n = 21)
#> <mix_effect> substitution 
#>  Local slope: 2.48604 
#>          A          B         C .prediction   .se_link   .lower   .upper
#>  0.6666667 0.00000000 0.3333333    5.002475 0.06115253 4.871316 5.133634
#>  0.6333333 0.03333333 0.3333333    5.157268 0.05556735 5.038087 5.276448
#>  0.6000000 0.06666667 0.3333333    5.304489 0.05091481 5.195288 5.413690
#>  0.5666667 0.10000000 0.3333333    5.444139 0.04716041 5.342990 5.545288
#>  0.5333333 0.13333333 0.3333333    5.576219 0.04424078 5.481332 5.671106
#>  0.5000000 0.16666667 0.3333333    5.700727 0.04206361 5.610510 5.790945
#>  0.4666667 0.20000000 0.3333333    5.817665 0.04051487 5.730769 5.904561
#>  0.4333333 0.23333333 0.3333333    5.927031 0.03947231 5.842372 6.011691
#>      .delta .effect_link .effect_se .effect_lower .effect_upper
#>  -0.3333333   -1.2072293 0.05980075    -1.3354892    -1.0789695
#>  -0.3000000   -1.0524369 0.05172722    -1.1633807    -0.9414930
#>  -0.2666667   -0.9052154 0.04424849    -1.0001190    -0.8103119
#>  -0.2333333   -0.7655650 0.03732979    -0.8456294    -0.6855006
#>  -0.2000000   -0.6334856 0.03092916    -0.6998220    -0.5671491
#>  -0.1666667   -0.5089771 0.02499664    -0.5625896    -0.4553647
#>  -0.1333333   -0.3920397 0.01947351    -0.4338062    -0.3502732
#>  -0.1000000   -0.2826733 0.01429212    -0.3133268    -0.2520197
#>  .effect_response
#>        -1.2072293
#>        -1.0524369
#>        -0.9052154
#>        -0.7655650
#>        -0.6334856
#>        -0.5089771
#>        -0.3920397
#>        -0.2826733
```
