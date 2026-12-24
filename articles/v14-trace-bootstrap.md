# Bootstrap uncertainty for component traces

Cox traces and Piepel’s constrained-region directions follow Cornell
(2002), sections 5.9.1 and 5.9.2. The bootstrap bands are an extension
of the package, not a procedure attributed to the book. A fixed
reference and fixed process settings are used across all refits.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C"))
d <- mix_demo_data("mixture",n_rep=3,seed=21)
f <- mix_fit("response",d,sp)
b <- mix_trace_bootstrap(f,type="cox",B=100,n=15,seed=31)
head(b$table)
```

    ##            A         B         C      .delta .trace_component .trace_point
    ## 1 0.00000000 0.5000000 0.5000000 -0.33333333                A            1
    ## 2 0.07142857 0.4642857 0.4642857 -0.26190476                A            2
    ## 3 0.14285714 0.4285714 0.4285714 -0.19047619                A            3
    ## 4 0.21428571 0.3928571 0.3928571 -0.11904762                A            4
    ## 5 0.28571429 0.3571429 0.3571429 -0.04761905                A            5
    ## 6 0.33333333 0.3333333 0.3333333  0.00000000                A            6
    ##   .trace_estimand .trace_estimate  .trace_se .trace_lower .trace_upper
    ## 1            mean        6.883088 0.07342400     6.764349     7.032932
    ## 2            mean        6.672141 0.05799441     6.576885     6.782996
    ## 3            mean        6.471708 0.04803025     6.381917     6.558896
    ## 4            mean        6.281789 0.04357296     6.203047     6.367412
    ## 5            mean        6.102386 0.04330250     6.035025     6.191701
    ## 6            mean        5.988625 0.04438755     5.924808     6.077954
    ##   .trace_sim_lower .trace_sim_upper .trace_status
    ## 1         6.665587         7.100590            ok
    ## 2         6.500345         6.843936            ok
    ## 3         6.329429         6.613986            ok
    ## 4         6.152715         6.410864            ok
    ## 5         5.974112         6.230660            ok
    ## 6         5.857137         6.120113            ok

``` r

b$band_status
```

    ##   mean effect 
    ##   "ok"   "ok"

The small B is used only for a quick vignette. For scientific analysis,
use at least 2000 successful draws when feasible and check sensitivity
to B and seed. Residual and parametric methods condition on the design;
the pairs method assumes exchangeable independent observations. Do not
resample individual subplots from a correlated split-plot design as
though they were independent.

Let $`f(x)`$ denote the fitted basis row and $`s`$ the reference. Mean
prediction is $`f(x)^T\hat\beta+o`$; the reference-relative effect with
constant known offset $`o`$ is $`(f(x)-f(s))^T\hat\beta`$. Every trace
uses the same coefficient draw in each replicate. The pointwise
intervals are percentile or pairs BCa. The simultaneous band uses the
empirical level quantile of the maximum absolute standardized deviation
across all requested components and all grid points, separately for each
estimand family. Standardization uses bootstrap standard deviations, not
replicate-specific studentization. This is approximate finite-grid
coverage, not a guarantee on a continuous curve and not prediction
coverage for future units.

``` r

mix_plot(b,estimand="effect",band="simultaneous")
mix_plot(b,estimand="mean",band="pointwise")
source(system.file("examples","trace-bootstrap-mixtures.R",package="mixRSMflow"))
```

Reference effects at zero displacement are identically zero. When the
bootstrap success rate is below `min_success`, confidence intervals and
bands are withheld. BCa may be unavailable when a jackknife fit is
singular or extreme quantiles cannot be resolved. A nonstructural zero
standard deviation prevents calculation of the simultaneous band for
that family. Inference is conditional on the selected model, fixed
reference and process settings. No bootstrap correction for model
selection or dependence is claimed.

Reference: Cornell, J. A. (2002). *Experiments with Mixtures*, 3rd ed.,
Wiley, pp. 254–265.
