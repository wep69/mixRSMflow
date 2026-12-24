# Simulated examples, not experimental observations or product recommendations.
library(mixRSMflow)
for (components in list(c("coco","compost","sand"),c("wheat","rice","oat"),c("resin","pigment","filler"))) {
  sp <- mix_spec(components, lower=.1, upper=.8)
  d <- mix_design(sp,"simplex_lattice",degree=2)$data
  d <- rbind(d,d)
  x <- as.matrix(d[components]); set.seed(91)
  d$response <- drop(x %*% c(4,6,8))+5*x[,1]*x[,2]+rnorm(nrow(d),sd=.1)
  fit <- mix_fit("response",d,sp,"scheffe_quadratic")
  print(mix_plot(fit,"ternary_filled",resolution=12,language="pt",show_design=TRUE))
  print(mix_plot(fit,"mean_se",resolution=12))
}
