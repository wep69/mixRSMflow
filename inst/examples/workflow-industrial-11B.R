# Simulated industrial chemistry: no manufacturing recipe or safety limits.
library(mixRSMflow)
sp <- mix_spec(c("resin","plasticizer"),lower=c(.2,.1),upper=c(.9,.8))
d <- expand.grid(resin=seq(.2,.9,length.out=7),temperature=c(1,2,3),rep=1:3)
d$plasticizer <- 1-d$resin
d$adhesion <- with(d,2+5*resin-3*resin^2+temperature*(.5+resin)) + rep(c(-.1,0,.1),each=21)
f <- mix_fit("adhesion",d,sp,model="scheffe_quadratic",process="temperature",process_order=1,mixture_process=TRUE)
opt <- mix_optimize(f,goal="cost",costs=c(resin=4,plasticizer=1),response_bounds=c(4,Inf),
  process_values=c(temperature=2),method="grid",grid_resolution=41,random_candidates=0)
p <- mix_plot(f,"binary_process_contour",language="pt")
profiles <- mix_plot(f,"binary_process_profiles",process_levels=c(1,2,3))
tabs <- list(mix_table(f,"coefficients"),mix_table(opt,"optimum"))
# A separate amount experiment: amount is not temperature.
a <- expand.grid(resin=seq(.2,.9,length.out=7),amount=c(1,2,3),rep=1:2)
a$plasticizer <- 1-a$resin
a$performance <- with(a,amount*(2+resin)+resin*plasticizer)+ifelse(a$rep==1,-.1,.1)
fa <- mix_fit_amount("performance",a,sp,amount="amount",order=1)
# mix_plot(fa,"binary_amount_surface",engine="base")
