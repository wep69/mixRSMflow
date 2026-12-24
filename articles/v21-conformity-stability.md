# Specification conformity and optimum stability

Conformity of a fitted mean and conformity of a future unit are distinct
estimands. The former uses joint bootstrap refits; the latter adds a
Gaussian residual vector using a fixed fitted covariance. A shared
residual vector across locations is a Monte Carlo device, not a model
for joint future observations at different locations. The response
limits must be defined scientifically; desirability knots do not
automatically define specifications.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep=3, seed=23)
f <- mix_multi_fit(c("quality","stability"),d,sp,model="scheffe_linear")
op <- mix_multiopt(f,c(quality="maximize",stability="maximize"),
 list(quality=list(low=0,high=20),stability=list(low=0,high=20)),
 constraints=list(quality=c(min=0)),resolution=4,random_candidates=0,compute_pareto=FALSE)
z <- mix_conformity(op,B=40,pareto=TRUE,seed=23)
head(z$map)
```

    ##     candidate_id         A         B         C mean_probability mean_mcse
    ## X              1 0.3333333 0.3333333 0.3333333                1         0
    ## X.1            2 0.5000000 0.2500000 0.2500000                1         0
    ## X.2            3 0.2500000 0.5000000 0.2500000                1         0
    ## X.3            4 0.2500000 0.2500000 0.5000000                1         0
    ## X.4            5 0.6666667 0.1666667 0.1666667                1         0
    ## X.5            6 0.1666667 0.6666667 0.1666667                1         0
    ##     future_probability future_mcse mean_probability_half
    ## X                    1           0                     1
    ## X.1                  1           0                     1
    ## X.2                  1           0                     1
    ## X.3                  1           0                     1
    ## X.4                  1           0                     1
    ## X.5                  1           0                     1
    ##     future_probability_half feasible_frequency near_optimum_frequency
    ## X                         1                  1                      0
    ## X.1                       1                  1                      0
    ## X.2                       1                  1                      0
    ## X.3                       1                  1                      0
    ## X.4                       1                  1                      0
    ## X.5                       1                  1                      0
    ##     near_given_feasible_rep pareto_frequency pareto_given_feasible_rep
    ## X                         0                0                         0
    ## X.1                       0                0                         0
    ## X.2                       0                0                         0
    ## X.3                       0                0                         0
    ## X.4                       0                0                         0
    ## X.5                       0                0                         0
    ##     optimum_frequency nominal_desirability cost risk_pass
    ## X                   0            0.3152144   NA      TRUE
    ## X.1                 0            0.3113749   NA      TRUE
    ## X.2                 0            0.3056351   NA      TRUE
    ## X.3                 0            0.3278354   NA      TRUE
    ## X.4                 0            0.3068185   NA      TRUE
    ## X.5                 0            0.2951089   NA      TRUE

``` r

head(z$marginal)
```

    ##   candidate_id response fitted_mean bootstrap_mean    mean_se future_sd
    ## 1            1  quality    6.075401       6.071285 0.04998263 0.2965071
    ## 2            2  quality    5.723778       5.718367 0.05865172 0.2980910
    ## 3            3  quality    6.216944       6.222535 0.05939310 0.2982377
    ## 4            4  quality    6.285483       6.272952 0.05475876 0.2973495
    ## 5            5  quality    5.372154       5.365449 0.07864079 0.3026592
    ## 6            6  quality    6.358486       6.373786 0.07703325 0.3022455
    ##   mean_probability mean_mcse future_probability future_mcse
    ## 1                1         0                  1           0
    ## 2                1         0                  1           0
    ## 3                1         0                  1           0
    ## 4                1         0                  1           0
    ## 5                1         0                  1           0
    ## 6                1         0                  1           0

``` r

z$diagnostics
```

    ## $B
    ## [1] 40
    ## 
    ## $evaluated
    ## [1] 40
    ## 
    ## $failed
    ## [1] 0
    ## 
    ## $feasible_replicates
    ## [1] 40
    ## 
    ## $half_evaluated
    ## [1] 20
    ## 
    ## $type
    ## [1] "future"
    ## 
    ## $predictive_seed
    ## [1] 104752
    ## 
    ## $min_probability
    ## [1] 0.95
    ## 
    ## $near_tol
    ## [1] 0.01
    ## 
    ## $pareto
    ## [1] TRUE
    ## 
    ## $include_cost
    ## [1] FALSE
    ## 
    ## $exact_specification_bounds
    ## [1] TRUE
    ## 
    ## $global_certificate
    ## [1] FALSE

``` r

z$risk_status
```

    ## [1] "finite_support_solution"

The map is a data table indexed by composition; no interpolation or
continuous coverage is implied. `mix_plot(z, type="future_probability")`
displays the finite ternary support;
`mix_plot(z, type="mean_se", response="quality")` displays the bootstrap
standard error in response units. Compare half-run and full-run
frequencies and their Monte Carlo standard errors; increase B where
needed. Zero Monte Carlo standard error at an empirical frequency of
zero or one does not establish certainty. Refits without a feasible
optimum remain in the conformity denominator. Near-optimal membership
uses an absolute score tolerance; exact selection follows the original
first-tie convention. The Pareto membership frequency is descriptive,
conditional on the specified fitted models and finite support. Risk
selection replaces response bounds by the estimated joint probability
threshold while retaining deterministic budget and nominal minimum
desirability. The objective remains nominal cost or desirability.
Post-selection validation with new experimental batches is essential.
For real applications choose a larger B and assess model adequacy,
covariance sensitivity and model-selection uncertainty.

For synthetic agricultural, food science and industrial chemistry
examples, see `inst/examples/conformity-mixtures.R` in the source
distribution. This module requires independent Gaussian unit-weight
models; hierarchical predictive conformity is not yet implemented. These
procedures extend the multiresponse optimization workflow discussed by
Cornell (2002), section 8.13, rather than reproducing a textbook
algorithm.
