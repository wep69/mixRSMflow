# Binary mixtures and one-dimensional feasible regions

For a two-component mixture, the composition has only one independent
coordinate. In original units, $`x_2=T-x_1`$. If other components are
fixed, replace $`T`$ by the total remaining for the two varying
components. The upper axis shows the complementary amount only when
exactly two components vary. A linear equality can also produce a
segment involving more than two varying components; in that case there
is no complementary axis. A true two-dimensional polygon is rejected
rather than projected onto a misleading curve. A singleton is displayed
as a point. These paths require a polytope; curved regions are not
included in this module.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B"),lower=c(.1,.2),upper=c(.8,.9),
               A=matrix(c(1,-1),1),b=.4)
x <- rep(seq(.1,.7,length.out=7),each=2)
d <- data.frame(A=x,B=1-x,y=2+8*x-6*x^2+rep(c(-.1,.1),7))
f <- mix_fit("y",d,sp,"scheffe_quadratic")
f1 <- mix_fit("y",d,sp,"scheffe_linear")
mix_plot(f,"binary_design",language="pt")
```

![](v25-binary-graphics_files/figure-html/unnamed-chunk-1-1.png)

``` r

mix_plot(f,"binary_confidence",resolution=101,language="pt")
```

![](v25-binary-graphics_files/figure-html/unnamed-chunk-1-2.png)

``` r

mix_plot(f,"binary_prediction",resolution=101,language="pt")
```

![](v25-binary-graphics_files/figure-html/unnamed-chunk-1-3.png)

The confidence interval concerns the estimated mean; the prediction
interval additionally includes the variance of a new independent
observation. Both are pointwise, not simultaneous bands. Prediction
intervals are restricted to unweighted Gaussian identity models.
`binary_mean_se` and `binary_variance` use the linear predictor scale.
`binary_residuals` uses all observed rows, not just one process setting.
`binary_design` uses point size for run multiplicity and never jitters
compositions outside the feasible segment.

``` r

mix_plot(list(linear=f1,quadratic=f),"binary_comparison",language="pt")
```

![](v25-binary-graphics_files/figure-html/unnamed-chunk-2-1.png)

``` r

mix_plot(f,"binary_blending",resolution=101,language="pt")
```

![](v25-binary-graphics_files/figure-html/unnamed-chunk-2-2.png)

``` r

mix_plot(f,"binary_effect",reference=.4,language="pt")
```

![](v25-binary-graphics_files/figure-html/unnamed-chunk-2-3.png)

``` r

a <- mix_binary_data(f,interval="confidence",contrast="additive")
head(a$grid)
```

    ##      .x .prediction   .lower   .upper        .se   .variance .baseline  .effect
    ## 1 0.100    2.740000 2.586743 2.893257 0.06963106 0.004848485    2.7400 0.000000
    ## 2 0.106    2.780584 2.632821 2.928347 0.06713500 0.004507108    2.7592 0.021384
    ## 3 0.112    2.820736 2.678244 2.963228 0.06474020 0.004191293    2.7784 0.042336
    ## 4 0.118    2.860456 2.723006 2.997906 0.06244917 0.003899899    2.7976 0.062856
    ## 5 0.124    2.899744 2.767103 3.032385 0.06026446 0.003631805    2.8168 0.082944
    ## 6 0.130    2.938600 2.810528 3.066672 0.05818863 0.003385917    2.8360 0.102600
    ##    .effect_se .effect_lower .effect_upper
    ## 1 0.000000000    0.00000000    0.00000000
    ## 2 0.003102064    0.01455640    0.02821160
    ## 3 0.006141460    0.02881874    0.05585326
    ## 4 0.009118188    0.04278700    0.08292500
    ## 5 0.012032248    0.05646120    0.10942680
    ## 6 0.014883640    0.06984133    0.13535867

For feasible endpoints $`a,b`$ and $`x(t)=(1-t)a+tb`$, the additive
reference is $`(1-t)\hat y(a)+t\hat y(b)`$. The departure is a linear
contrast in the model coefficients, with covariance computed from the
contrast vector, not by treating the three predictions as independent. A
positive departure is not necessarily beneficial, since some responses
should be minimized. Restricted anchors need not be pure; the departure
describes curvature along the feasible segment, not global synergy. The
reference contrast compares the prediction with the feasible focal value
`reference`, defaulting to the midpoint. It is a finite change, not a
derivative. Both contrasts require a Gaussian identity model.

For a mixture-process model, specify `process_values` (otherwise
observed medians) and `offset_value` if needed. Observations appear on
response plots only when they match all selected settings; these curves
are conditional, not averages over process factors. A comparison
requires identical observed data, response, specification, process
variables, weights, offsets, family and link.

``` r

p <- mix_plot(f,"binary_confidence",language="pt",secondary_axis=TRUE)
mix_export_plot(p,"binary.pdf")
mix_export_plot(p,"binary.tiff",dpi=600)
w <- mix_plot(f,"binary_response",engine="plotly",secondary_axis=FALSE)
mix_export_plot(w,"binary.html")
```

Interactive conversion may not preserve the secondary axis; use the
primary axis when needed. The default
[`mix_plot()`](https://wep69.github.io/mixRSMflow/reference/mix_plot.md)
for binary polytopes now draws the response curve or design segment;
explicit `type="residuals"` retains the legacy diagnostic plot. General
one-dimensional polytopes can be requested explicitly, even when
automatic dimensionality detection is skipped for computational cost.
Optimization, bootstrap stability and conformity are covered in v26
(09E); varying process surfaces are deferred to 09F.
