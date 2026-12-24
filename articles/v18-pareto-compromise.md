# Pareto fronts and multiobjective compromise

The finite candidate support from
[`mix_multiopt()`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md)
can be evaluated without refitting. A target objective is represented by
negative absolute deviation. All objectives are oriented so larger is
better. Cost is an optional additional objective to minimize. Strict
dominance requires at least one strictly improved objective and no
deteriorated objective. Equivalent candidates remain in the front.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep = 2, seed = 23)
f <- mix_multi_fit(c("quality", "stability"), d, sp, model = "scheffe_quadratic")
op <- mix_multiopt(f, c(quality="maximize",stability="maximize"),
 list(quality=list(low=min(d$quality),high=max(d$quality)),
 stability=list(low=min(d$stability),high=max(d$stability))),
 costs=c(A=1,B=2,C=3),resolution=8,random_candidates=0,compute_pareto=FALSE)
cp <- mix_compromise(op,include_cost=TRUE,
 weight_scenarios=rbind(c(quality=3,stability=1,.cost=1),c(quality=1,stability=1,.cost=3)),
 epsilon=c(.cost=-2.5),primary="quality")
cp$selected
```

    ## $loss
    ## [1] 61
    ## 
    ## $ideal_distance
    ## [1] 57
    ## 
    ## $topsis
    ## [1] 57

``` r

cp$epsilon_selected
```

    ## [1] 29

``` r

head(cp$sensitivity)
```

    ##   scenario         method candidate_id
    ## 1        1           loss           13
    ## 2        1 ideal_distance           34
    ## 3        1         topsis           29
    ## 4        2           loss           23
    ## 5        2 ideal_distance           57
    ## 6        2         topsis           61

With range-normalized utility $`u_j`$, loss is the weighted L1 shortfall
from 1 and ideal distance is weighted L2 shortfall. The range-normalized
TOPSIS variant uses Euclidean distances on coordinates $`w_j u_j`$ to
positive and negative ideals; it is not the conventional
vector-normalized implementation. Constant objectives are excluded. All
scales are fixed on the original feasible support before epsilon
filtering. Weight scenarios are preferences, not probabilities. An empty
epsilon set means no sampled candidate passed; it does not prove
continuous infeasibility. Response bounds concern predicted means, not
predictive probabilities. These methods extend the desirability and
overlay discussion in Cornell (2002), section 8.13; TOPSIS is a separate
decision method (Lai, Liu and Hwang, 1994,
<https://www.sciencedirect.com/science/article/pii/0377221794902828>).

See `inst/examples/pareto-mixtures.R` in the source for simulated
agronomy, food science and industrial chemistry applications.
