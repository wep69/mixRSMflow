# Synthetic teaching examples only; not experimental findings or formulation advice.
library(mixRSMflow)
set.seed(606)
# Agronomy: dry mass (g/plant), constrained mixtures; anchors are feasible blends.
sp <- mix_spec(c("coconut","compost","sand"),lower=rep(.1,3))
d <- mix_design_runs(mix_design(sp,"simplex_lattice",degree=4),replicates=3,seed=60)$data
d$mass <- with(d,6*coconut+8*compost+4*sand+5*coconut*compost+rnorm(nrow(d),sd=.3))
f <- mix_fit("mass",d,sp)
a <- rbind(fiber=c(coconut=.8,compost=.1,sand=.1),organic=c(coconut=.1,compost=.8,sand=.1),mineral=c(coconut=.1,compost=.1,sand=.8))
print(mix_blending_effects(f,anchors=a,B=1000,seed=61)$table)
print(mix_component_importance(f,type="piepel")$table)
# Food science: instrumental texture (arbitrary units); assumed pure anchors feasible in this simulation.
sp <- mix_spec(c("wheat","rice","oat"))
d <- mix_design_runs(mix_design(sp,"simplex_lattice",degree=3),replicates=4,seed=62)$data
d$texture <- with(d,20*wheat+15*rice+18*oat+12*wheat*oat+27*wheat*rice*oat+rnorm(nrow(d),sd=.5))
f <- mix_fit("texture",d,sp,model="scheffe_special_cubic")
print(mix_blending_effects(f,goal="maximize",B=1000,seed=63)$table)
# Industrial chemistry: simulated viscosity (mPa s), minimizing within a feasible region.
sp <- mix_spec(c("resin","pigment","filler"),lower=rep(.1,3))
d <- mix_design_runs(mix_design(sp,"simplex_lattice",degree=4),replicates=3,seed=64)$data
d$viscosity <- with(d,90*resin+45*(pigment+filler)+30*resin*(pigment+filler)+rnorm(nrow(d),sd=1))
f <- mix_fit("viscosity",d,sp)
a <- rbind(resin_rich=c(resin=.8,pigment=.1,filler=.1),pigment_rich=c(resin=.1,pigment=.8,filler=.1),filler_rich=c(resin=.1,pigment=.1,filler=.8))
print(mix_blending_effects(f,anchors=a,goal="minimize")$table)
print(mix_component_merge_test(f,c("pigment","filler"))$test)
