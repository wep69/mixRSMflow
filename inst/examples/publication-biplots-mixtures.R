# Simulated agronomy, food science and industrial chemistry data.
library(mixRSMflow)
for(cc in list(c("coco","compost","sand"),c("wheat","rice","oat"),c("resin","pigment","filler"))) {
  sp<-mix_spec(cc,lower=.1); d<-mix_design(sp,"simplex_lattice",degree=2)$data; d<-rbind(d,d)
  x<-as.matrix(d[cc]); set.seed(109)
  d$performance<-drop(x%*%c(6,9,4))+rnorm(nrow(d),sd=.1)
  d$cost<-drop(x%*%c(2,5,1))+rnorm(nrow(d),sd=.05)
  d$stability<-drop(x%*%c(8,3,6))+rnorm(nrow(d),sd=.1)
  mf<-mix_multi_fit(c("performance","cost","stability"),d,sp,model="scheffe_linear")
  bp<-mix_effect_biplot(mf,directions=c(performance="maximize",cost="minimize",stability="maximize"),language="pt")
  print(bp$effects); print(bp$quality); print(mix_plot(bp))
  print(mix_biplot(mf,resolution=8,plot=FALSE)$explained_variance)
}
