# Simulated food-science responses in arbitrary units; no sensory claims.
library(mixRSMflow)
sp <- mix_spec(c("wheat","rice","oat"),lower=.05,upper=.9)
design <- mix_design(sp,"simplex_lattice",degree=4)
d <- design$data[rep(seq_len(nrow(design$data)),each=3),]
set.seed(102); e <- rnorm(nrow(d),sd=.1); u <- rnorm(nrow(d),sd=.06)
d$texture <- with(d,5*wheat+9*rice+7*oat)+e
d$water_activity <- with(d,.65*wheat+.48*rice+.55*oat)+.03*e+.03*u
mf <- mix_multi_fit(c("texture","water_activity"),d,sp,model="scheffe_linear")
op <- mix_multiopt(mf,c(texture="maximize",water_activity="minimize"),
  list(texture=list(low=5,high=9),water_activity=list(low=.48,high=.65)),
  constraints=list(texture=c(min=6),water_activity=c(max=.62)),
  costs=c(wheat=2,rice=4,oat=3),resolution=8,random_candidates=0)
cp <- mix_compromise(op,include_cost=TRUE)
conf <- mix_conformity(op,B=50,min_probability=.9,pareto=TRUE,include_cost=TRUE,seed=102)
tabs <- list(mix_table(op,"desirability"),mix_table(cp,"pareto"),mix_table(conf,"conformity"))
p <- mix_plot(conf,"future_probability")
# No feasible risk-selected candidate is also a valid result. B=50 is illustrative.
