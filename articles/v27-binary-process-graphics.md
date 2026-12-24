# Binary mixture-process and mixture-amount graphics

For two components, the composition coordinate has one degree of
freedom. A numeric process variable adds an independent coordinate. The
same construction applies to a nondegenerate line in a
higher-dimensional constrained mixture. No composition is renormalized
for prediction. The grid combines the feasible segment with the marginal
observed process range. This does not guarantee joint design support,
and extrapolation within an unsampled joint region remains possible.
Additional process variables are fixed at medians or supplied settings.
For amount models, total amount must be positive and is distinct from
the composition total.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B"),lower=c(.1,.3),upper=c(.7,.9))
d <- expand.grid(A=seq(.1,.7,length.out=7),temperature=c(1,2,3),rep=1:2)
d$B <- 1-d$A
d$y <- 2+8*d$A-6*d$A^2+.5*d$temperature+2*d$A*d$temperature+ifelse(d$rep==1,-.1,.1)
d$quality <- 4-2*d$A+.2*d$temperature+ifelse(d$rep==1,-.05,.05)
f <- mix_fit("y",d,sp,process="temperature",process_order=1,mixture_process=TRUE)
a <- mix_binary_process_data(f,resolution=21,process_resolution=11,quantity="mean_se")
head(a$grid)
```

    ##     .x .z .prediction        .se   .variance     .value
    ## 1 0.10  1      3.4400 0.06085806 0.003703704 0.06085806
    ## 2 0.13  1      3.6986 0.05085729 0.002586464 0.05085729
    ## 3 0.16  1      3.9464 0.04328630 0.001873704 0.04328630
    ## 4 0.19  1      4.1834 0.03833794 0.001469797 0.03833794
    ## 5 0.22  1      4.4096 0.03592173 0.001290370 0.03592173
    ## 6 0.25  1      4.6250 0.03552883 0.001262297 0.03552883

``` r

mix_plot(f,"binary_process_contour",language="pt")
```

![](v27-binary-process-graphics_files/figure-html/unnamed-chunk-1-1.png)

``` r

mix_plot(f,"binary_process_profiles",process_levels=c(1,2,3))
```

![](v27-binary-process-graphics_files/figure-html/unnamed-chunk-1-2.png)

``` r

mix_plot(f,"binary_process_uncertainty",quantity="mean_se")
```

![](v27-binary-process-graphics_files/figure-html/unnamed-chunk-1-3.png)

``` r

mix_plot(f,"binary_process_surface",engine="base",views=1,resolution=15)
```

![](v27-binary-process-graphics_files/figure-html/unnamed-chunk-1-4.png)

Uncertainty is the standard error or variance of the fitted linear
predictor, not that of a future observation. Contours use a regular
sampled grid; irregular levels are displayed as points. The default
profiles use five numeric settings. For multiresponse maps, stored
response limits, desirability criteria and budget are evaluated at new
nodes. These are nominal model predictions, not probabilities of
specification conformity or certified continuous feasible regions.

``` r

g <- mix_fit("quality",d,sp,process="temperature",process_order=1,mixture_process=TRUE)
mo <- mix_multiopt(list(y=f,quality=g),c(y="maximize",quality="minimize"),
 list(y=list(low=2,high=10),quality=list(low=2,high=5)),
 constraints=list(y=c(min=4)),process_values=c(temperature=2),resolution=12,random_candidates=0)
mix_plot(mo,"binary_process_overlay",language="pt")
```

![](v27-binary-process-graphics_files/figure-html/unnamed-chunk-2-1.png)

``` r

mix_plot(mo,"binary_process_desirability",language="pt")
```

![](v27-binary-process-graphics_files/figure-html/unnamed-chunk-2-2.png)

In a separate simulated amount experiment, relabel the process column as
the actual positive total amount. When an amount varies, costs use that
amount per node rather than the amount from the original optimum. This
does not optimize anew.

``` r

dose_data <- d; dose_data$amount <- d$temperature
fa <- mix_fit_amount("y",dose_data,sp,amount="amount",order=1)
mix_plot(fa,"binary_amount_surface",engine="base",views=1,resolution=15)
```

![](v27-binary-process-graphics_files/figure-html/unnamed-chunk-3-1.png)

Optional interactive Plotly surface or wireframe: use `engine="plotly"`
and `file="surface.html"`. Static surfaces use base vector output in
PDF/SVG; two-dimensional plots use ggplot2. The Shiny application now
allows one numeric process variable or amount, binary plot selection,
PDF export and optional Plotly preview. Multiresponse decisions and
advanced fixed settings remain API workflows. Runtime and visual
certification are deferred to the local R validation gate.
