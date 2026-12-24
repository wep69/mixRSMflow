# Constrained multiresponse mixture optimization

Cornell (2002), section 8.13, equations 8.84–8.86, describes two-sided
and one-sided desirability and their geometric mean. Separate
target-side exponents encode asymmetric preferences; response
importances in the weighted geometric mean are a package extension. Hard
bounds on predicted means are evaluated independently of desirability.
Zero global desirability signals an unacceptable compromise even if hard
bounds are met. An overlay tabulates the intersection of constraints on
the evaluated support; it is not an exact continuous feasible-region
boundary. Grid is the default for backward compatibility; hybrid is a
heuristic with multi-start chord refinement and no global certificate.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C"))
d <- mix_design(sp,"simplex_lattice",degree=3)$data
d <- d[rep(seq_len(nrow(d)),each=2),]
e <- rep(c(-.01,.01),nrow(d)/2)
d$y1 <- d$A+e; d$y2 <- d$B-e
f <- mix_multi_fit(c("y1","y2"),d,sp,model="scheffe_linear")
g <- c(y1="maximize",y2="maximize")
s <- list(y1=list(low=0,high=1),y2=list(low=0,high=1))
op <- mix_multiopt(f,g,s,response_weights=c(y1=2,y2=1),resolution=6,random_candidates=0)
op$composition
```

    ##         A         B         C 
    ## 0.6666667 0.3333333 0.0000000

``` r

op$overall
```

    ## [1] 0.5291337

``` r

cost <- mix_multiopt(f,g,s,objective="cost",costs=c(A=3,B=2,C=1),amount=2,
  constraints=list(y1=c(min=.2),y2=c(min=.3)),method="hybrid",resolution=4,
  random_candidates=0,n_starts=2,max_iter=5,compute_pareto=FALSE)
cost$composition
```

    ##   A   B   C 
    ## 0.2 0.3 0.5

``` r

cost$cost
```

    ## [1] 3.4

``` r

head(cost$overlay)
```

    ##             A         B         C        y1        y2     .d_y1     .d_y2
    ## X   0.3333333 0.3333333 0.3333333 0.3333333 0.3333333 0.3333333 0.3333333
    ## X.1 0.5000000 0.2500000 0.2500000 0.5000000 0.2500000 0.5000000 0.2500000
    ## X.2 0.2500000 0.5000000 0.2500000 0.2500000 0.5000000 0.2500000 0.5000000
    ## X.3 0.2500000 0.2500000 0.5000000 0.2500000 0.2500000 0.2500000 0.2500000
    ## X.4 0.6666667 0.1666667 0.1666667 0.6666667 0.1666667 0.6666667 0.1666667
    ## X.5 0.1666667 0.6666667 0.1666667 0.1666667 0.6666667 0.1666667 0.6666667
    ##     .pass_y1 .pass_y2 overall_desirability feasible .acceptable .cost
    ## X       TRUE     TRUE            0.3333333     TRUE        TRUE   4.0
    ## X.1     TRUE    FALSE            0.3535534    FALSE       FALSE   4.5
    ## X.2     TRUE     TRUE            0.3535534     TRUE        TRUE   4.0
    ## X.3     TRUE    FALSE            0.2500000    FALSE       FALSE   3.5
    ## X.4     TRUE    FALSE            0.3333333    FALSE       FALSE   5.0
    ## X.5    FALSE     TRUE            0.3333333    FALSE       FALSE   4.0
    ##     .budget_pass .desirability_pass
    ## X           TRUE               TRUE
    ## X.1         TRUE               TRUE
    ## X.2         TRUE               TRUE
    ## X.3         TRUE               TRUE
    ## X.4         TRUE               TRUE
    ## X.5         TRUE               TRUE

The independent analytic references are $`(2/3,1/3,0)`$ for the weighted
compromise and $`(.2,.3,.5)`$ with total cost 3.4 for the economic
problem. Inputs are synthetic. For applications in substrates, flour
formulations and industrial coatings, see
`system.file("examples", "multiresponse-mixtures.R", package="mixRSMflow")`.
For three components `mix_plot(cost,type="overlay")` displays candidate
status. Mean-response feasibility is not a guarantee of individual
specification compliance; joint uncertainty is planned for phase 08.
