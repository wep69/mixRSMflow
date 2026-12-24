# Synthetic teaching scenarios. Costs and responses are arbitrary, not market data.
library(mixRSMflow)
set.seed(2026)
scenarios <- list(
  substrate=list(components=c("coconut","compost","sand"),response="dry_mass_g",cost=c(4,3,1),means=c(8,10,4),minimum=7),
  food=list(components=c("wheat","rice","oat"),response="texture_score",cost=c(2,4,3),means=c(5,9,7),minimum=7),
  industrial=list(components=c("resin","pigment","filler"),response="adhesion_score",cost=c(8,5,2),means=c(10,7,3),minimum=7))
for (s in scenarios) {
  sp <- mix_spec(s$components,lower=.05,upper=.9)
  d <- mix_design(sp,"simplex_lattice",degree=5)$data
  d <- d[rep(seq_len(nrow(d)),each=3),]
  X <- as.matrix(d[s$components]); d[[s$response]] <- drop(X%*%s$means)+2*X[,1]*X[,2]+rnorm(nrow(d),0,.05)
  f <- mix_fit(s$response,d,sp)
  op <- mix_optimize(f,goal="cost",costs=stats::setNames(s$cost,s$components),response_bounds=c(s$minimum,Inf),grid_resolution=10,random_candidates=100,n_starts=2,max_iter=6)
  print(op); print(op$search[c("initial_score","final_score","global_certificate")])
}
