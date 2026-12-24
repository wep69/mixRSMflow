library(mixRSMflow)
# Simulated illustrations, not experimental findings.
for (area in c("Agronomia","Ciencia dos Alimentos","Quimica Industrial")) {
  cc <- switch(area,Agronomia=c("fibra","composto"),"Ciencia dos Alimentos"=c("trigo","arroz"),"Quimica Industrial"=c("resina","plastificante"))
  sp <- mix_spec(cc,lower=c(.1,.3),upper=c(.7,.9))
  x <- rep(seq(.1,.7,length.out=7),each=2); e <- rep(c(-.1,.1),7)
  d <- data.frame(A=x,B=1-x,y=2+8*x-6*x^2+e,z=1+3*x+e/2); names(d)[1:2]<-cc
  f <- mix_fit("y",d,sp,"scheffe_quadratic")
  costs <- stats::setNames(c(3,1),cc)
  o <- mix_optimize(f,goal="cost",costs=costs,response_bounds=c(3,Inf),method="grid",grid_resolution=21,random_candidates=0)
  print(mix_plot(o,"binary_cost",language="pt")); print(mix_plot(o,"binary_near_optimum",language="pt"))
  nd <- mix_binary_data(f,21)$compositions
  b <- mix_bootstrap(f,B=30,newdata=nd,goal="maximize",method="parametric",seed=1)
  print(mix_plot(b,"binary_bootstrap",language="pt")); print(mix_plot(b,"binary_optimum_density",language="pt",distribution="ecdf"))
  mf <- mix_multi_fit(c("y","z"),d,sp,model="scheffe_quadratic")
  mo <- mix_multiopt(mf,c(y="maximize",z="minimize"),list(y=list(low=2,high=5),z=list(low=1,high=4)),constraints=list(y=c(min=3)),costs=costs,resolution=12,random_candidates=0)
  for(tp in c("binary_desirability","binary_overlay","binary_pareto")) print(mix_plot(mo,tp,language="pt"))
  co <- mix_conformity(mo,B=30,pareto=TRUE,seed=7)
  print(mix_plot(co,"binary_conformity",language="pt")); print(mix_plot(co,"binary_stability",quantity="pareto_frequency",language="pt"))
}
