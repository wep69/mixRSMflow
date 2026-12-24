# Binary mixture decisions and uncertainty

The graphical coordinate is one original component amount; the
complementary axis is shown only when two components vary. All decision
plots consume existing results rather than optimizing again. Nominal
single-response curves evaluate the fitted model at the stored fixed
process settings and offset; candidate feasibility is evaluated at the
displayed nodes. For finite multiresponse supports, the plots show
individual candidates without connecting them into an inferred
continuous region.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B"),lower=c(.1,.3),upper=c(.7,.9))
x <- rep(seq(.1,.7,length.out=7),each=2); e <- rep(c(-.1,.1),7)
d <- data.frame(A=x,B=1-x,y=2+8*x-6*x^2+e,z=1+3*x+e/2)
f <- mix_fit("y",d,sp,"scheffe_quadratic")
o <- mix_optimize(f,goal="cost",costs=c(A=3,B=1),response_bounds=c(3,Inf),
                  method="grid",grid_resolution=21,random_candidates=0)
mix_plot(o,"binary_optimum",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-1-1.png)

``` r

mix_plot(o,"binary_cost",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-1-2.png)

``` r

mix_plot(o,"binary_near_optimum",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-1-3.png)

The star represents the stored optimum for the original objective, not
necessarily the optimum of the plotted quantity. Green points represent
stored near-optima; their tolerance is available in
`mix_binary_decision_data(o,"binary_near_optimum")$info`. No continuous
region or global optimum is certified.

``` r

nd <- mix_binary_data(f,21)$compositions
b <- mix_bootstrap(f,B=30,newdata=nd,goal="maximize",method="parametric",seed=1)
mix_plot(b,"binary_bootstrap",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-2-1.png)

``` r

mix_plot(b,"binary_optimum_density",distribution="histogram",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-2-2.png)

``` r

mix_plot(b,"binary_optimum_density",distribution="ecdf",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-2-3.png)

The bands connect pointwise intervals at evaluated nodes only, not
simultaneous bands. The mean curve requires distinct composition
coordinates and fixed process/offset settings. The empirical
distribution conditions on finite recorded optima, retains boundary
atoms, and reports their count and the number of attempted replicates.
No kernel smoothing is used. A legacy bootstrap object without
specification metadata requires the original `spec`; unknown historical
offsets are labeled. A density plot supports optimum CI, ordinary,
multivariate and mixed bootstrap objects that retain optimum draws. A
stability plot also supports multivariate and mixed bootstrap selection
frequencies, with an explicit denominator.

``` r

mf <- mix_multi_fit(c("y","z"),d,sp,model="scheffe_quadratic")
mo <- mix_multiopt(mf,c(y="maximize",z="minimize"),
   list(y=list(low=2,high=5),z=list(low=1,high=4)),
   constraints=list(y=c(min=3)),costs=c(A=3,B=1),resolution=12,random_candidates=0)
mix_plot(mo,"binary_desirability",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-3-1.png)

``` r

mix_plot(mo,"binary_overlay",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-3-2.png)

``` r

mix_plot(mo,"binary_pareto",include_cost=TRUE,language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-3-3.png)

``` r

co <- mix_conformity(mo,B=30,pareto=TRUE,seed=7)
mix_plot(co,"binary_conformity",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-3-4.png)

``` r

mix_plot(co,"binary_conformity",quantity="mean_probability",response="y",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-3-5.png)

``` r

mix_plot(co,"binary_stability",quantity="pareto_frequency",language="pt")
```

![](v26-binary-decisions_files/figure-html/unnamed-chunk-3-6.png)

The overlay distinguishes each response restriction, budget, minimum
desirability and joint feasibility. Pareto membership is recomputed from
the original finite feasible candidate support, using all responses (and
optionally cost), not from a two-objective projection. Conformity
distinguishes fitted mean and future observation, marginal and joint.
Stability frequencies are not predictive probabilities. Small B is used
here only for illustration; increase B and assess Monte Carlo error in
applications.
[`mix_binary_decision_data()`](https://wep69.github.io/mixRSMflow/reference/mix_binary_decision_data.md)
returns the exact plotting support for independent inspection.
PDF/SVG/TIFF/PNG and Plotly/HTML follow the existing export interface.
Plotly may drop the complementary axis. The development snapshot has no
R runtime or rendered visual validation.
