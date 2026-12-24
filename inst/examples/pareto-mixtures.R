# Synthetic examples. Costs and responses are arbitrary pedagogical units.
library(mixRSMflow)
set.seed(2026)
cases <- list(substrate=list(c("coconut","compost","sand"),c(7,10,3),c(.3,.6,1.2),c(4,3,1)),
 food=list(c("wheat","rice","oat"),c(5,9,7),c(.65,.48,.55),c(2,4,3)),
 industrial=list(c("resin","pigment","filler"),c(10,7,3),c(8,4,2),c(8,5,2)))
for(s in cases) {
  sp <- mix_spec(s[[1]],lower=.05,upper=.9)
  d <- mix_design(sp,"simplex_lattice",degree=4)$data
  d <- d[rep(seq_len(nrow(d)),each=3),]; X <- as.matrix(d[s[[1]]])
  d$performance <- drop(X%*%s[[2]])+rnorm(nrow(d),0,.02)
  d$undesired <- drop(X%*%s[[3]])+rnorm(nrow(d),0,.002)
  mf <- mix_multi_fit(c("performance","undesired"),d,sp,model="scheffe_linear")
  op <- mix_multiopt(mf,c(performance="maximize",undesired="minimize"),
    list(performance=list(low=min(s[[2]]),high=max(s[[2]])),undesired=list(low=min(s[[3]]),high=max(s[[3]]))),
    costs=stats::setNames(s[[4]],s[[1]]),resolution=12,random_candidates=0,compute_pareto=FALSE)
  W <- rbind(c(performance=4,undesired=1,.cost=1),c(performance=1,undesired=1,.cost=4))
  cp <- mix_compromise(op,include_cost=TRUE,weight_scenarios=W,
    epsilon=c(.cost=-mean(s[[4]])),primary="performance")
  print(cp$selected); print(cp$epsilon_selected); print(cp$sensitivity)
}
