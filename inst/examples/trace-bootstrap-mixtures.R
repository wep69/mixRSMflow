# Synthetic teaching data only. No industrial or agronomic recommendations.
library(mixRSMflow)
set.seed(601)
# Agronomy: substrate composition and dry mass (g/plant).
sp <- mix_spec(c("coconut","compost","sand"), lower=c(.1,.1,.1),upper=c(.8,.8,.8))
d <- mix_design_runs(mix_design(sp,"simplex_lattice",degree=5),replicates=3,seed=22)$data
d$mass <- with(d,6*coconut+8*compost+4*sand+5*coconut*compost+rnorm(nrow(d),sd=.3))
f <- mix_fit("mass",d,sp)
substrate <- mix_trace_bootstrap(f,type="piepel",B=2000,seed=61,n=51)
print(utils::head(substrate$table))
# Food science: flour composition and instrumental texture (arbitrary units).
sp2 <- mix_spec(c("wheat","rice","oat"))
d2 <- mix_design_runs(mix_design(sp2,"simplex_lattice",degree=3),replicates=4,seed=23)$data
d2$texture <- with(d2,20*wheat+15*rice+18*oat+12*wheat*oat+rnorm(nrow(d2),sd=.6))
f2 <- mix_fit("texture",d2,sp2)
food <- mix_trace_bootstrap(f2,type="cox",B=2000,method="parametric",seed=62,n=51)
print(utils::head(food$table))
# Industrial chemistry: independently prepared coating samples, not split plots.
sp3 <- mix_spec(c("resin","pigment","filler"),lower=c(.2,.1,.1),upper=c(.8,.5,.5))
d3 <- mix_design_runs(mix_design(sp3,"simplex_lattice",degree=5),replicates=3,seed=24)$data
d3$viscosity <- with(d3,9*resin+5*pigment+3*filler+4*resin*pigment+rnorm(nrow(d3),sd=.25))
f3 <- mix_fit("viscosity",d3,sp3)
coating <- mix_trace_bootstrap(f3,type="piepel",B=2000,method="parametric",seed=63,n=51)
print(utils::head(coating$table))
# Optional plots and export from the same table:
# mix_plot(coating, estimand="effect", band="simultaneous", file="trace.pdf")
# mix_plot(food, estimand="mean", band="pointwise")
# Pairs BCa is available for exchangeable independent observations only;
# do not apply it automatically to designed fixed-X observations or split plots.
