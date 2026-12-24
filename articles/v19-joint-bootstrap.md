# Joint bootstrap and multiresponse optimum uncertainty

Joint resampling preserves the pairing of responses on each independent
experimental unit. For Gaussian models sharing a design matrix, the
estimated error covariance is the residual crossproduct divided by
residual degrees of freedom. The parametric method simulates correlated
error vectors, residual resampling draws entire centered
leverage-adjusted vectors, and pairs resamples the same original rows
for every response. This is an extension to the optimization discussion
in Cornell (2002), section 8.13, not a method attributed to the book.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep=3, seed=23)
f <- mix_multi_fit(c("quality", "stability"), d, sp, model="scheffe_linear")
op <- mix_multiopt(f,c(quality="maximize",stability="maximize"),
 list(quality=list(low=min(d$quality)-1,high=max(d$quality)+1),
 stability=list(low=min(d$stability)-1,high=max(d$stability)+1)),
 resolution=5,random_candidates=0,compute_pareto=FALSE)
b <- mix_multi_bootstrap(op,B=50,method="parametric",seed=81)
b$residual_covariance
```

    ##               quality   stability
    ## quality   0.085418204 0.008568941
    ## stability 0.008568941 0.033925104

``` r

b$intervals
```

    ##          estimand                 term  estimate  n  std_error    lower
    ## 1     coefficient            quality:A 4.6689064 50 0.12588302 4.493156
    ## 2     coefficient            quality:B 6.6415703 50 0.12587831 6.444969
    ## 3     coefficient            quality:C 6.9157274 50 0.12219407 6.709385
    ## 4     coefficient          stability:A 7.4768027 50 0.08779959 7.278840
    ## 5     coefficient          stability:B 4.4154379 50 0.08157750 4.246043
    ## 6     coefficient          stability:C 7.7331553 50 0.08022726 7.598707
    ## 7      fixed_mean              quality 6.9157274 50 0.12219407 6.709385
    ## 8      fixed_mean            stability 7.7331553 50 0.08022726 7.598707
    ## 9      fixed_mean overall_desirability 0.7420364 50 0.01719307 0.719957
    ## 10 finite_optimum                    A 0.0000000 50 0.00000000 0.000000
    ## 11 finite_optimum                    B 0.0000000 50 0.00000000 0.000000
    ## 12 finite_optimum                    C 1.0000000 50 0.00000000 1.000000
    ## 13 finite_optimum              quality 6.9157274 50 0.12219407 6.709385
    ## 14 finite_optimum            stability 7.7331553 50 0.08022726 7.598707
    ## 15 finite_optimum overall_desirability 0.7420364 50 0.01719307 0.719957
    ## 16 finite_optimum                .cost        NA  0         NA       NA
    ##        upper
    ## 1  4.9287555
    ## 2  6.9453220
    ## 3  7.1320305
    ## 4  7.6421042
    ## 5  4.5654212
    ## 6  7.8913029
    ## 7  7.1320305
    ## 8  7.8913029
    ## 9  0.7689305
    ## 10 0.0000000
    ## 11 0.0000000
    ## 12 1.0000000
    ## 13 7.1320305
    ## 14 7.8913029
    ## 15 0.7689305
    ## 16        NA

``` r

table(b$status$status)
```

    ## 
    ## ok 
    ## 50

``` r

head(b$selection)
```

    ##   candidate_id count frequency_attempted frequency_conditional
    ## 1            1     0                   0                     0
    ## 2            2     0                   0                     0
    ## 3            3     0                   0                     0
    ## 4            4     0                   0                     0
    ## 5            5     0                   0                     0
    ## 6            6     0                   0                     0

The original finite support includes candidates previously excluded by
response constraints. Each replicate rechecks all hard response limits,
budget and minimum desirability before selecting the optimum.
Fixed-location mean predictions are distinct from reoptimized
predictions. Percentiles for an optimum are conditional on feasibility
and successful refitting; they are not joint confidence regions for
compositions. Selection frequencies are conditional on model and finite
support and not probabilities of future product conformity. Rank
failures and no-feasible outcomes are reported separately. Ties use the
first stored candidate. No claim of continuous optimality,
repeated-sampling coverage, BCa, or dependent-data validity is made. See
`inst/examples/joint-bootstrap-mixtures.R` in the source for simulated
agronomy, food science and industrial chemistry applications.
