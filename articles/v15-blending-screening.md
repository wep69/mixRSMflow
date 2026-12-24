# Blending departures and component screening

Cornell (2002), sections 2.2 and 2.4, relates the quadratic coefficient
to four times the departure from the additive midpoint response for
unit-total pure mixtures. Section 5.7 defines effects through
proportional substitutions, including contrasts (5.29)–(5.34). These
effects are dependent. A nonsignificant test is not evidence of
practical equivalence. The package adds goal-oriented classifications,
multiplicity adjustment, path-based descriptive importance and bootstrap
uncertainty.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C"))
d <- mix_demo_data("mixture",n_rep=3,seed=7)
f <- mix_fit("response",d,sp)
a <- mix_blending_effects(f,B=100,seed=2)
a$table
```

    ##     anchors order           contrast    estimate         se       lower
    ## 1     A + B     2    total_departure  0.84946398 0.11609710  0.60985134
    ## 2     A + C     2    total_departure -0.48630736 0.11609710 -0.72592000
    ## 3     B + C     2    total_departure -0.07508542 0.11609710 -0.31469806
    ## 4 A + B + C     3    total_departure  0.12803164 0.08991821 -0.05755042
    ## 5 A + B + C     3 additional_ternary  0.00000000 0.00000000  0.00000000
    ##        upper family_lower family_upper      p_value   p_adjusted
    ## 1  1.0890766    0.5359747    1.1629532 1.475746e-07 5.902984e-07
    ## 2 -0.2466947   -0.7997966   -0.1728181 3.266589e-04 9.799768e-04
    ## 3  0.1645272   -0.3885747    0.2384038 5.239336e-01 5.239336e-01
    ## 4  0.3136137   -0.1147685    0.3708318 1.673570e-01 3.347140e-01
    ## 5  0.0000000    0.0000000    0.0000000           NA           NA
    ##            status        interpretation  boot_lower boot_upper boot_sim_lower
    ## 1              ok           synergistic  0.63531588  1.1377286     0.52128496
    ## 2              ok          antagonistic -0.68910967 -0.2518863    -0.75721673
    ## 3              ok          inconclusive -0.31008326  0.1106442    -0.36722757
    ## 4              ok          inconclusive -0.02089801  0.2863296    -0.08951425
    ## 5 structural_zero structural_additivity  0.00000000  0.0000000     0.00000000
    ##   boot_sim_upper boot_status
    ## 1      1.1776430          ok
    ## 2     -0.2153980          ok
    ## 3      0.2170567          ok
    ## 4      0.3455775          ok
    ## 5      0.0000000          ok

``` r

z <- mix_component_importance(f,type="cox",n=51)
z$table
```

    ##   component span       rms response_range endpoint_effect path_status
    ## 1         A    1 0.6663520      1.9201901      -1.9201901          ok
    ## 2         B    1 0.2532247      0.9196721       0.7012383          ok
    ## 3         C    1 0.4051046      1.0683124       0.9308806          ok
    ##        slope        se       lower      upper family_lower family_upper
    ## 1 -1.6530572 0.1636817 -1.99087957 -1.3152348   -2.0743151   -1.2317993
    ## 2  1.3795931 0.1636817  1.04177073  1.7174155    0.9583352    1.8008510
    ## 3  0.2734641 0.1636817 -0.06435834  0.6112864   -0.1477938    0.6947219
    ##        p_value   p_adjusted status relative_importance rank
    ## 1 4.052047e-10 1.215614e-09     ok           0.5030281    1
    ## 2 1.237933e-08 2.475866e-08     ok           0.1911590    3
    ## 3 1.077713e-01 1.077713e-01     ok           0.3058129    2

``` r

z$joint_test
```

    ##          F df1 df2      p_value
    ## 1 58.60844   2  24 5.806251e-10

``` r

mix_component_merge_test(f,c("A","B"))$test
```

    ##          F df1 df2      p_value
    ## 1 82.77764   3  24 8.475354e-13

For a set of anchors, the total departure is the predicted response at
their barycenter minus the mean of their predicted responses. For three
anchors the additional contrast subtracts four ninths of each binary
midpoint departure. It isolates the ternary cubic contribution only in
the stated canonical pure-anchor setting; otherwise it is a contrast
among feasible formulations. A positive departure is beneficial for a
maximization goal, and a negative departure for minimization. The
classification uses Bonferroni family intervals; Holm-adjusted p-values
are also reported. Structural zeros reflect the assumed model, not
evidence from data. Percentile bootstrap and approximate simultaneous
max-standardized bands reuse coefficient draws; inference conditions on
the model and anchors.

Path importance is the RMS departure from the reference, averaged
uniformly along each feasible line segment using trapezoidal quadrature.
The normalized score describes relative sensitivity on those paths, not
explained variance. The local slopes are finite differences; their joint
test concerns the computed contrasts, not global inactivity. An optional
predeclared equivalence margin enables local TOST with multiplicity
adjustment. Aggregation restrictions for a full linear or quadratic
Scheffe model test whether two components can enter through their sum;
non-rejection is insufficient to decide aggregation, and no model is
automatically reduced.

Restricted designs require feasible anchors. Use
`mix_blending_effects(f, anchors = a)` where `a` has named mixture
columns. Examples in `inst/examples/blending-screening-mixtures.R` use
simulated substrate, flour and coating responses. Bootstrap supports
independent Gaussian fits only. Avoid extrapolation even inside the
specification if the actual design does not adequately cover the
anchors. Assess lack of fit and validate with new experimental units.

Reference: Cornell, J. A. (2002). *Experiments with Mixtures*, 3rd ed.,
Wiley, pp. 25–35, 244–254.
