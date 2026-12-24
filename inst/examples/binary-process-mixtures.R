# All data and units are simulated for teaching.
library(mixRSMflow)
set.seed(1096)
examples <- list(agronomy=c("Coconut_fibre","Compost","Substrate_amount"),food_science=c("Wheat_flour","Rice_flour","Baking_temperature"),industrial_chemistry=c("Resin","Plasticizer","Curing_time"))
results <- lapply(examples,function(nm) {
  sp <- mix_spec(nm[1:2],lower=c(.1,.3),upper=c(.7,.9))
  d <- expand.grid(x=seq(.1,.7,length.out=7),z=c(1,2,3),rep=1:2)
  d[[nm[1]]] <- d$x; d[[nm[2]]] <- 1-d$x; d[[nm[3]]] <- d$z
  d$performance <- 2+8*d$x-6*d$x^2+.5*d$z+2*d$x*d$z+rnorm(nrow(d),sd=.1)
  d$quality <- 4-2*d$x+.2*d$z+rnorm(nrow(d),sd=.05)
  f <- mix_fit("performance",d,sp,process=nm[3],process_order=1,mixture_process=TRUE)
  g <- mix_fit("quality",d,sp,process=nm[3],process_order=1,mixture_process=TRUE)
  pv <- setNames(2,nm[3])
  opt <- mix_multiopt(list(performance=f,quality=g),c(performance="maximize",quality="minimize"),list(performance=list(low=2,high=10),quality=list(low=2,high=5)),constraints=list(performance=c(min=4)),process_values=pv,resolution=15,random_candidates=0)
  list(fit=f,contour=mix_plot(f,"binary_process_contour",language="pt"),profiles=mix_plot(f,"binary_process_profiles",process_levels=c(1,2,3)),uncertainty=mix_plot(f,"binary_process_uncertainty"),overlay=mix_plot(opt,"binary_process_overlay"),desirability=mix_plot(opt,"binary_process_desirability"),amount_fit=if(nm[3]=="Substrate_amount") mix_fit_amount("performance",d,sp,amount=nm[3],order=1) else NULL)
})
# For a genuine mixture-amount study, the process column must measure total amount, not temperature or time.
# mix_plot(results$agronomy$amount_fit,"binary_amount_surface",engine="base",file="amount.pdf")
# mix_plot(results$food_science$fit,"binary_process_surface",engine="plotly",file="surface.html")
