# Simulated independent experimental units, not agronomic recommendations.
library(mixRSMflow)
sp <- mix_spec(c("coconut", "compost"), lower=c(.1,.2), upper=c(.8,.9))
design <- mix_design(sp,"simplex_lattice",degree=6)
d <- design$data[rep(seq_len(nrow(design$data)),each=3),]
d$dry_mass <- with(d, 4*coconut+7*compost+9*coconut*compost) + rep(c(-.2,0,.2),nrow(d)/3)
f <- mix_fit("dry_mass",d,sp,model="scheffe_quadratic")
linear <- mix_fit("dry_mass",d,sp,model="scheffe_linear")
comparison <- mix_compare(linear,f)
opt <- mix_optimize(f,goal="maximize",method="grid",grid_resolution=41,random_candidates=0)
nd <- mix_binary_data(f,resolution=41)$compositions
bt <- mix_bootstrap(f,B=50,method="parametric",newdata=nd,goal="maximize",seed=101)
tabs <- list(mix_table(f,"anova",language="pt"),mix_table(f,"coefficients",language="pt"),mix_table(opt,"optimum",language="pt"))
p <- mix_plot(f,"binary_confidence",language="pt")
# Optional output: mix_export_bundle(tabs,tempdir(),plots=list(p))
# Check diagnostics before interpreting optima; B=50 is for teaching only.
