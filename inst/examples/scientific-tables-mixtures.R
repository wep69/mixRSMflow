# Simulated examples; no empirical conclusions are implied.
library(mixRSMflow)
for (components in list(c("coco","compost","sand"),c("wheat","rice","oat"),c("resin","pigment","filler"))) {
  sp <- mix_spec(components)
  d <- mix_design(sp,"simplex_lattice",degree=3,randomize=FALSE)
  dat <- d$data[rep(seq_len(nrow(d$data)),each=2),,drop=FALSE]
  x <- as.matrix(dat[components]); dat$y <- drop(x%*%c(2,3,5))+4*x[,1]*x[,2]+rep(c(-.1,.1),nrow(d$data))
  f <- mix_fit("y",dat,sp); g <- mix_fit("y",dat,sp,"scheffe_linear")
  print(mix_table(d,language="pt")); print(mix_table(f,"anova",language="pt"))
  print(mix_table(f,"coefficients",language="pt")); print(mix_table(list(linear=g,quadratic=f),criterion="PRESS"))
  print(mix_table(f,"diagnostic_summary"))
}
