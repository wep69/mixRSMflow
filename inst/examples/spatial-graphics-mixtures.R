# Simulated data: examples are pedagogical, not empirical recommendations.
library(mixRSMflow)
for (components in list(c("coco","compost","sand","perlite"),c("wheat","rice","oat","pea"),c("resin","pigment","filler","additive"))) {
  sp <- mix_spec(components,lower=.05,upper=.85)
  d <- mix_design(sp,"simplex_lattice",degree=2)$data; d <- rbind(d,d)
  x <- as.matrix(d[components]); set.seed(92)
  d$response <- drop(x %*% c(4,6,8,10))+3*x[,1]*x[,2]+rnorm(nrow(d),sd=.1)
  fit <- mix_fit("response",d,sp,"scheffe_quadratic")
  mesh <- mix_spatial_mesh(fit,subdivisions=1)
  mix_plot(mesh,"tetrahedron_points",engine="base")
  mix_plot(mix_isosurface(mesh,mean(range(mesh$values))),engine="base",views=1)
  fixed <- setNames(.2,components[4]); slice <- mix_spatial_mesh(fit,fixed=fixed)
  print(mix_plot(slice,"slice_ternary",language="pt"))
  mix_plot(fit,"slice3d",fixed=fixed,quantity="mean_se",views=1,engine="base")
}
