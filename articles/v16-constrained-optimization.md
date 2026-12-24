# Constrained and economic mixture optimization

For a mixture total $`T`$ and quantity $`a`$, the ingredient cost is
$`a\sum_i c_i x_i/T`$. Ingredient costs must use the same currency and
physical unit. Optimize this cost subject to the fitted mean response
lying within the supplied bounds. These are deterministic mean-response
constraints, not probabilities of compliance. Cornell (2002), sections
1.1 and 8.13, motivates constrained product formulation; the chord
algorithm and economic objective are extensions of this package.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C"))
d <- mix_design(sp,"simplex_lattice",degree=3)$data
d <- d[rep(seq_len(nrow(d)),each=2),]
d$y <- with(d,4*A+10*B+7*C)+rep(c(-.02,.02),nrow(d)/2)
f <- mix_fit("y",d,sp,"scheffe_linear")
op <- mix_optimize(f,goal="cost",costs=c(A=1,B=3,C=4),
                   response_bounds=c(8,Inf),grid_resolution=5,
                   random_candidates=0,n_starts=2,max_iter=3)
op
```

    ## <mix_optimum> cost 
    ## Composition:
    ##        A        B        C 
    ## 0.333333 0.666667 0.000000 
    ## Cost: 2.333333 
    ## Predicted response: 8 
    ## Conditional model interval: 7.984367 to 8.015633 
    ## Near-optimal candidate points: 1

``` r

op$search[c("initial_score","final_score","global_certificate")]
```

    ## $initial_score
    ## [1] -2.6
    ## 
    ## $final_score
    ## [1] -2.333333
    ## 
    ## $global_certificate
    ## [1] FALSE

When no grid candidate meets the response bounds, hybrid first attempts
to restore feasibility by minimizing the response-bound violation. For
[`mix_fit_amount()`](https://wep69.github.io/mixRSMflow/reference/mix_fit_amount.md)
the default cost amount equals the fixed amount setting, and
inconsistent explicit amounts are rejected. Hybrid refinement samples
feasible chords and brackets sign-changing crossings of the response
bounds. It is a multi-start heuristic, not a global certificate.
Increase candidate coverage and compare starts, especially for
disconnected or narrow response-feasible regions. The near-optimal set
is a sampled set, not a continuous confidence region. The confidence
interval is for the fitted mean at the selected composition and does not
account for optimization selection. The existing optimum uncertainty
module rejects economic and response-constrained objectives until a
matching resampling procedure is available. Process variables are held
at explicit settings or their observed medians, and offsets must be
specified for offset fits. Check the actual experimental coverage and
confirm the predicted optimum with independent runs.

Reference: Cornell, J. A. (2002). *Experiments with Mixtures*, 3rd ed.,
Wiley.
