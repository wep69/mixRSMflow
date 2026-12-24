# Simulated examples only; response limits and costs are pedagogical.
library(mixRSMflow)
set.seed(2026)
scenarios <- list(
 list(comp=c("coconut","compost","sand"),resp=c("dry_mass_g","bulk_density"),b1=c(8,10,4),b2=c(.3,.6,1.2),limits=c(6,.9),cost=c(4,3,1)),
 list(comp=c("wheat","rice","oat"),resp=c("texture_score","water_activity"),b1=c(5,9,7),b2=c(.65,.48,.55),limits=c(6,.62),cost=c(2,4,3)),
 list(comp=c("resin","pigment","filler"),resp=c("adhesion_score","viscosity_index"),b1=c(10,7,3),b2=c(8,4,2),limits=c(5,7),cost=c(8,5,2)))
for(s in scenarios) {
  sp <- mix_spec(s$comp,lower=.05,upper=.9)
  d <- mix_design(sp,"simplex_lattice",degree=4)$data
  d <- d[rep(seq_len(nrow(d)),each=4),]; X <- as.matrix(d[s$comp])
  e <- rnorm(nrow(d)); v <- rnorm(nrow(d))
  d[[s$resp[1]]] <- drop(X%*%s$b1)+.15*e
  d[[s$resp[2]]] <- drop(X%*%s$b2)+.02*(.65*e+sqrt(1-.65^2)*v)
  f <- mix_multi_fit(s$resp,d,sp,model="scheffe_linear")
  op <- mix_multiopt(f,stats::setNames(c("maximize","minimize"),s$resp),
    stats::setNames(list(list(low=min(s$b1),high=max(s$b1)),list(low=min(s$b2),high=max(s$b2))),s$resp),
    constraints=stats::setNames(list(c(min=s$limits[1]),c(max=s$limits[2])),s$resp),
    costs=stats::setNames(s$cost,s$comp),objective="cost",resolution=8,random_candidates=0,compute_pareto=FALSE)
  z <- mix_conformity(op,B=300,min_probability=.9,pareto=TRUE,include_cost=TRUE,seed=2026)
  print(z$risk_selected); print(z$diagnostics)
}
