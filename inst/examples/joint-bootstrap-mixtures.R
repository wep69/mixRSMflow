# Synthetic teaching scenarios: arbitrary response units and costs, not recommendations.
library(mixRSMflow)
set.seed(2026)
scenarios <- list(
  substrate=list(components=c("coconut","compost","sand"),r1="dry_mass_g",r2="bulk_density",m1=c(8,10,4),m2=c(.3,.6,1.2),cost=c(4,3,1),limits=c(6,.9)),
  food=list(components=c("wheat","rice","oat"),r1="texture_score",r2="water_activity",m1=c(5,9,7),m2=c(.65,.48,.55),cost=c(2,4,3),limits=c(6,.62)),
  industrial=list(components=c("resin","pigment","filler"),r1="adhesion_score",r2="viscosity_index",m1=c(10,7,3),m2=c(8,4,2),cost=c(8,5,2),limits=c(5,7)))
for(s in scenarios) {
  sp <- mix_spec(s$components,lower=.05,upper=.9)
  d <- mix_design(sp,"simplex_lattice",degree=4)$data
  d <- d[rep(seq_len(nrow(d)),each=3),]; X <- as.matrix(d[s$components])
  e <- rnorm(nrow(d)); z <- rnorm(nrow(d))
  d[[s$r1]] <- drop(X%*%s$m1)+.02*e
  d[[s$r2]] <- drop(X%*%s$m2)+.002*(.7*e+sqrt(1-.7^2)*z)
  resp <- c(s$r1,s$r2); f <- mix_multi_fit(resp,d,sp,model="scheffe_linear")
  goals <- stats::setNames(c("maximize","minimize"),resp)
  settings <- stats::setNames(list(list(low=min(s$m1),high=max(s$m1)),list(low=min(s$m2),high=max(s$m2))),resp)
  constraints <- stats::setNames(list(c(min=s$limits[1]),c(max=s$limits[2])),resp)
  costs <- stats::setNames(s$cost,s$components)
  op <- mix_multiopt(f,goals,settings,constraints=constraints,costs=costs,method="hybrid",resolution=8,random_candidates=0,n_starts=2,max_iter=5,compute_pareto=FALSE)
  print(mix_multi_bootstrap(op,B=200,method="parametric",seed=2026)$intervals)
  eco <- mix_multiopt(f,goals,settings,constraints=constraints,costs=costs,objective="cost",min_desirability=.1,method="hybrid",resolution=8,random_candidates=0,n_starts=2,max_iter=5,compute_pareto=FALSE)
  print(mix_multi_bootstrap(eco,B=200,method="residual",seed=2026)$intervals)
}
