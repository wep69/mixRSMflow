# Synthetic teaching examples, not real experimental results or formulations.
library(mixRSMflow)
set.seed(20261210)
# Food science 1: flour blend, response texture (arbitrary instrument units).
sp <- mix_spec(c("wheat","rice","oat"))
d <- mix_design(sp,"simplex_lattice",degree=3)
f <- mix_design_runs(d, replicates=3, seed=42)$data
f$texture <- with(f, 20*wheat+15*rice+18*oat+12*wheat*oat+rnorm(nrow(f),sd=0.6))
fit_food <- mix_fit("texture", f, sp)
print(mix_anova(fit_food)); print(mix_effects(fit_food,component="oat")$total_effect_link)
# Food science 2: a fixed blend of cereal ingredients crossed with two
# alternative profiles of a plant-protein category, response sensory score.
sp2 <- mix_spec(c("wheat","rice","pea","soy"))
food2 <- mix_categorized_design(sp2,list(cereal=c("wheat","rice"),protein=c("pea","soy")),
  category_totals=matrix(c(.8,.2,.6,.4,.4,.6),ncol=2,byrow=TRUE),
  within_mix=list(cereal=c(wheat=.7,rice=.3),protein=rbind(c(.8,.2),c(.3,.7))))
# Fixed cereal ratio induces nonestimability of separate wheat/rice effects.
print(mix_estimability(food2,model="scheffe_linear"))
# Fit the reduced model in category total and protein composition instead.
f2 <- mix_design_runs(food2,replicates=3,seed=44)$data
f2$protein_total <- f2$pea+f2$soy
f2$sensory <- 7-2*f2$protein_total+0.8*f2$pea+rnorm(nrow(f2),sd=.15)
print(summary(lm(sensory~protein_total+pea,data=f2)))
# Industrial chemistry 1: coating blend, viscosity and dose (synthetic units).
sp3 <- mix_spec(c("resin","pigment","filler"))
d3 <- mix_design(sp3,"mixture_amount",amount=c(1,2,3),base_type="simplex_lattice",degree=2)
f3 <- d3$data[rep(seq_len(nrow(d3$data)),each=3),]; f3$.run <- seq_len(nrow(f3))
f3$viscosity <- with(f3, 9*resin+5*pigment+3*filler+2*.amount+resin*.amount^2+rnorm(nrow(f3),sd=.25))
fit_chem <- mix_fit_amount("viscosity",f3,sp3)
print(mix_anova(fit_chem)); print(mix_effects(fit_chem,component="resin",process_values=c(.amount=2))$local_slope_link)
# Industrial chemistry 2: waterborne film performance, curing temperature
# is hard to change. Whole plots are independently randomized in blocks.
sp4 <- mix_spec(c("polymerA","polymerB","binder"))
d4 <- mix_split_plot_design(sp4,list(temp=c(40,60),speed=c(1,2)),"temp",blocks=4,seed=45)
f4 <- d4$data; u <- rnorm(length(unique(f4$.whole_plot)),sd=.8); v <- rnorm(4,sd=.5)
f4$performance <- with(f4, 10*polymerA+12*polymerB+9*binder+.04*temp+.3*speed+v[.block]+u[.whole_plot]+rnorm(nrow(f4),sd=.4))
if(requireNamespace("lme4",quietly=TRUE)) {
  fm <- mix_fit_mixed("performance",f4,sp4,random="(1|.block)+(1|.whole_plot)",model="scheffe_linear",process=c("temp","speed"),process_order=1)
  print(mix_variance_components(fm)); print(head(mix_predict(fm,interval="confidence")))
}
