# Simulated examples for agronomy, food science and industrial chemistry.
library(mixRSMflow)
for (components in list(c("coco","compost","sand"),c("wheat","rice","oat"),c("resin","pigment","filler"))) {
  sp <- mix_spec(components)
  d <- mix_design(sp,"simplex_lattice",degree=2,randomize=FALSE)$data
  dat <- d[rep(seq_len(nrow(d)),each=3),,drop=FALSE]; x <- as.matrix(dat[components])
  e <- rep(c(-.1,0,.1),nrow(d))
  dat$quality <- drop(x%*%c(2,3,5))+2*x[,1]*x[,2]+e
  dat$stability <- drop(x%*%c(5,3,2))+.5*e
  f <- mix_fit("quality",dat,sp)
  print(mix_table(mix_effects(f,component=components[1]),language="pt"))
  print(mix_table(mix_blending_effects(f),"blending"))
  m <- mix_multi_fit(c("quality","stability"),dat,sp)
  o <- mix_multiopt(m,c(quality="maximize",stability="maximize"),list(quality=list(low=1,high=6),stability=list(low=1,high=6)),resolution=6,random_candidates=0)
  print(mix_table(o)); print(mix_table(o,"pareto"))
  b <- mix_multi_bootstrap(o,B=100,seed=42)
  print(mix_table(b)); print(mix_table(b,"bootstrap_diagnostics"))
}
