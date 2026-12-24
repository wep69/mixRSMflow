# Bootstrap and auditable inference in mixture experiments

The examples use simulated data; no textbook or field measurements are
reproduced. A Scheffe basis can span the constant vector without an
explicit intercept. Centered ANOVA then uses rank minus one regression
degrees of freedom.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 3, seed = 45)
f <- mix_fit("response", d, sp)
mix_anova(f)
```

    ##        source df          SS          MS          F      p_value
    ## 1  Regression  5 14.62784899 2.925569798 84.0747152 2.068896e-14
    ## 2    Residual 24  0.83513426 0.034797261         NA           NA
    ## 3 Lack of fit  4  0.01934724 0.004836809  0.1185802 9.743118e-01
    ## 4  Pure error 20  0.81578702 0.040789351         NA           NA
    ## 5       Total 29 15.46298325          NA         NA           NA

``` r

mix_compare(f)
```

    ##   id             model engine  n p       AIC      BIC      RMSE    PRESS
    ## 1  1 scheffe_quadratic     lm 30 6 -8.304493 1.503889 0.1668467 1.142436
    ##   condition_number        R2 R2_adjusted R2_predicted  R2_type
    ## 1         8.443439 0.9459914   0.9347396     0.926118 centered

Residual and parametric resampling assume independent Gaussian
observations. Pairs resampling requires exchangeability; it is not an
automatic substitute for a design-aware cluster bootstrap. The short
runs here illustrate syntax, not production confidence intervals.

``` r

b <- mix_bootstrap(f, B = 49, method = "parametric", seed = 77)
b$intervals
```

    ##      estimand term    estimate  std_error      lower      upper status
    ## 1 coefficient    A  4.65854544 0.13234947  4.4114643  4.8800594     ok
    ## 2 coefficient    B  6.16333429 0.09862774  5.9282814  6.3123689     ok
    ## 3 coefficient    C  7.27754419 0.10119781  7.0772060  7.4353733     ok
    ## 4 coefficient  A:B  2.18567653 0.43817764  1.4258408  3.0515943     ok
    ## 5 coefficient  A:C -1.77975763 0.50766554 -2.7062819 -0.8523064     ok
    ## 6 coefficient  B:C -0.06195362 0.46249325 -0.8783792  0.7872595     ok

``` r

mix_plot(b)
```

![](v12-bootstrap-audit-agronomy_files/figure-html/unnamed-chunk-2-1.png)

Pointwise intervals for a Cox trace use the same table as the plot. They
are not simultaneous bands.

``` r

tr <- mix_effects(f, "cox", component = "A", n = 21)
bt <- mix_bootstrap(f, B = 49, newdata = tr$path, seed = 78)
mix_plot(bt, type = "bootstrap_trace", component = "A")
```

![](v12-bootstrap-audit-agronomy_files/figure-html/unnamed-chunk-3-1.png)

An optimum evaluated on a finite set is not a global continuous optimum.
Marginal percentile intervals for composition do not constitute a joint
simplex confidence region. For two agronomic simulations, including a
blend by fertilizer dose design, see
`system.file("examples", "agronomic-mixtures.R", package = "mixRSMflow")`.
