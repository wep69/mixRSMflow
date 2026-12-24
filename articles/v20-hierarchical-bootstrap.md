# Hierarchical bootstrap for mixed mixture models

Cornell (2002), Appendix 7A, gives a split-plot covariance model with
independent block, whole-plot and observation errors. The bootstrap
implemented here is a later methodological extension: the parametric
method draws new Gaussian random effects and residuals on the original
design; cluster cases resamples exchangeable outer clusters intact,
giving copied clusters and nested groups new identifiers. It does not
resample subplots independently. See [lme4 simulation
documentation](https://lme4.github.io/lme4/reference/simulate.merMod.html)
and [Bootstrapping Clustered Data in R using
lmeresampler](https://journal.r-project.org/articles/RJ-2023-015/).

``` r

library(mixRSMflow)
if (requireNamespace("lme4",quietly=TRUE)) {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_split_plot_design(sp,list(temp=c(40,60)),"temp",blocks=12,whole_plot_reps=2,base_type="simplex_lattice",degree=1,seed=45)$data
  set.seed(81)
  b <- rnorm(max(d$.block),sd=1.5); w <- rnorm(max(d$.whole_plot),sd=.9)
  d$y <- with(d,4*A+6*B+8*C+.03*temp+b[.block]+w[.whole_plot]+rnorm(nrow(d),sd=.35))
  f <- mix_fit_mixed("y",d,sp,random="(1|.block)+(1|.whole_plot)",model="scheffe_linear",process="temp",process_order=1)
  cand <- data.frame(A=c(1,0,0),B=c(0,1,0),C=c(0,0,1),temp=50)
  bt <- mix_mixed_bootstrap(f,B=20,method="parametric",newdata=cand,candidates=cand,seed=41)
  bt$intervals
  table(bt$status$status,bt$status$singular,useNA="ifany")
}
```

    ##     
    ##      FALSE
    ##   ok    20

Small B is used only for a quick tutorial. For real inference choose
enough replicates, check convergence and boundary frequencies, and
assess Monte Carlo error. Cases resampling requires exchangeable
independent outer clusters and globally nested simple random-intercept
IDs; do not use it to resample fixed treatment blocks indiscriminately.
Singular converged refits are retained and flagged. Intervals are
marginal, and optimum intervals are conditional on successful feasible
search over the supplied finite support. The output describes
fixed-effect population means, not future individual outcomes. The
industrial, food and agricultural examples are simulated
(`inst/examples/hierarchical-mixtures.R`).

For an installed package, optional `workers = 2L` uses independent PSOCK
processes. Each replicate receives its own predetermined seed regardless
of the worker count. Compare serial and parallel results on your
installation before production use. `bt$diagnostics` reports event
counts, denominators and Monte Carlo standard errors of frequencies;
`bt$status$stage` and `bt$replicate_notes` retain failure details. These
standard errors are not parameter confidence intervals.

## Variance components

The variance component extraction is not an inferential test of a zero
variance. A boundary estimate may be singular.

``` r

if (exists("f") && inherits(f,"mix_fit_mixed")) {
  mix_variance_components(f)$components
}
```

    ##           grp        var1 var2      vcov     sdcor
    ## 1 .whole_plot (Intercept) <NA> 0.6960848 0.8343170
    ## 2      .block (Intercept) <NA> 1.4010607 1.1836641
    ## 3    Residual        <NA> <NA> 0.1130373 0.3362102
