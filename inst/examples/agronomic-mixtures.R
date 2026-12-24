# Synthetic teaching examples, not field data or agronomic recommendations.
library(mixRSMflow)
set.seed(20261210)
# Example 1: substrate (volume fractions).
sp <- mix_spec(c("coconut","compost","sand"), lower=c(.1,.1,.1),upper=c(.8,.8,.8))
d0 <- mix_design(sp,"simplex_lattice",degree=10)$data
d <- d0[rep(seq_len(nrow(d0)),each=3),]
d$dry_mass_g <- with(d, 6*coconut+8*compost+4*sand+5*coconut*compost-2*compost*sand)+rnorm(nrow(d),0,.3)
d$cost_index <- with(d, 4*coconut+3*compost+sand)+rnorm(nrow(d),0,.08)
f <- mix_fit("dry_mass_g",d,sp)
print(mix_anova(f)); print(mix_compare(f))
print(mix_diagnose(f)); print(mix_optimize(f,method="grid",random_candidates=0))
trace <- mix_effects(f,type="cox",component="compost",n=21)
b <- mix_bootstrap(f, B=199, newdata=trace$path, seed=123)
print(mix_plot(b,type="bootstrap_trace",component="compost"))
# Example 2: fertilizer blend crossed with total amount, kg/ha.
sp2 <- mix_spec(c("source1","source2","source3"))
a0 <- mix_design(sp2,"mixture_amount",base_type="simplex_centroid",amount=c(100,200,300))$data
a <- a0[rep(seq_len(nrow(a0)),each=3),]
a$dose100 <- (a$.amount-200)/100 # centered dose, per 100 kg/ha
# Simulated response, not an agronomic recommendation.
a$yield_kg_ha <- with(a, 3500*source1+4200*source2+3900*source3+500*source1*source2+250*dose100-150*dose100^2+100*source2*dose100)+rnorm(nrow(a),0,100)
f2 <- mix_fit("yield_kg_ha",a,sp2,model="scheffe_quadratic",process="dose100",process_order=2,mixture_process=FALSE)
print(mix_anova(f2)); print(mix_compare(f2)); print(mix_diagnose(f2))
# Evaluate specific feasible mixture and dose, not implicit median only.
print(mix_predict(f2,data.frame(source1=.2,source2=.6,source3=.2,dose100=1),interval="confidence"))
