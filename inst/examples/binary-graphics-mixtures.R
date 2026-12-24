# All examples are simulated; component names are descriptive, not real measurements.
library(mixRSMflow)
set.seed(1094)
examples <- list(
  agronomy=c("Coconut_fibre","Compost"),
  food_science=c("Wheat_flour","Rice_flour"),
  industrial_chemistry=c("Resin","Plasticizer")
)
results <- lapply(examples,function(cc) {
  sp <- mix_spec(cc,lower=c(.1,.2),upper=c(.85,.9),A=matrix(c(1,-1),1),b=.5)
  x <- rep(seq(.1,.75,length.out=9),each=3)
  d <- as.data.frame(cbind(x,1-x)); names(d)<-cc
  d$response <- 4+6*x-4*x^2+rnorm(length(x),sd=.18)
  f <- mix_fit("response",d,sp,"scheffe_quadratic")
  f1 <- mix_fit("response",d,sp,"scheffe_linear")
  types <- c("binary_design","binary_response","binary_confidence","binary_prediction","binary_blending","binary_mean_se","binary_variance","binary_residuals","binary_effect")
  plots <- lapply(types,function(tp) mix_plot(f,tp,resolution=101,language="pt")); names(plots)<-types
  plots$binary_comparison <- mix_plot(list(linear=f1,quadratic=f),"binary_comparison",language="pt")
  list(fit=f,plots=plots,path=mix_binary_data(f,interval="confidence",contrast="additive"))
})
# print(results$agronomy$plots$binary_confidence)
# mix_export_plot(results$food_science$plots$binary_prediction,"binary-food.tiff",dpi=600)
