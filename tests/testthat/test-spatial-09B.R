test_that("tetrahedral fan and midpoint refinement conserve volume", {
  sp <- mix_spec(c("A","B","C","D"))
  volume <- function(m) sum(apply(m$cells,1,function(i) {
    p <- mixRSMflow:::.mix_tetra_xyz(m$nodes[i,],1)
    abs(det(sweep(p[-1,,drop=FALSE],2,p[1,],"-")))/6
  }))
  for(s in 0:2) {
    m <- mixRSMflow:::.mix_volume_mesh(sp,s)
    expect_equal(nrow(m$cells),4*8^s)
    expect_equal(volume(m),sqrt(2)/12,tolerance=1e-10)
    expect_true(all(abs(rowSums(m$nodes)-1)<1e-10))
  }
  sp <- mix_spec(c("A","B","C","D"),lower=.1)
  expect_equal(volume(mixRSMflow:::.mix_volume_mesh(sp,1)),sqrt(2)/12*.6^3,tolerance=1e-10)
})

test_that("linear isosurface and slice retain original compositions", {
  sp <- mix_spec(c("A","B","C","D"),lower=.1)
  d <- mix_design(sp,"simplex_lattice",degree=2)$data
  d <- rbind(d,d); d$y <- d$D+rep(c(-.001,.001),each=nrow(d)/2)
  f <- mix_fit("y",d,sp,"scheffe_linear")
  m <- mix_spatial_mesh(f,subdivisions=1)
  iso <- mix_isosurface(m,.35)
  expect_equal(iso$nodes$D,rep(.35,nrow(iso$nodes)),tolerance=1e-9)
  expect_true(all(apply(iso$nodes,1,mixRSMflow:::.mix_feasible,spec=sp)))
  area <- function(i) {p <- iso$xyz[i,]; a<-p[2,]-p[1,]; b<-p[3,]-p[1,]; sqrt(sum(a*a)*sum(b*b)-sum(a*b)^2)/2}
  expect_equal(sum(apply(iso$faces,1,area)),sqrt(3)/4*.35^2,tolerance=1e-8)
  sl <- mix_spatial_mesh(f,fixed=c(D=.35),resolution=3)
  expect_equal(sl$nodes$D,rep(.35,nrow(sl$nodes)))
  expect_equal(sl$values,rep(.35,nrow(sl$nodes)),tolerance=1e-9)
  expect_no_error(ggplot2::ggplot_build(mix_plot(sl,"slice_ternary")))
  expect_error(mix_spatial_mesh(f,fixed=c(D=.99)),"bounds|Bounds|lower|upper")
  expect_error(mix_isosurface(m,2),"strictly inside")
  for(tp in c("surface3d","wireframe")) {
    file <- tempfile(fileext=".pdf"); mix_plot(sl,tp,file=file,views=1)
    expect_gt(file.info(file)$size,0); unlink(file)
  }
  file<-tempfile(fileext=".pdf"); mix_plot(iso,"isosurface",file=file,views=1)
  expect_gt(file.info(file)$size,0); unlink(file)
})

test_that("nominal desirability spatial values reuse fitted settings", {
  sp<-mix_spec(c("A","B","C")); d<-mix_design(sp,"simplex_lattice",degree=2)$data
  d<-rbind(d,d); d$y<-d$A+rep(c(-.01,.01),each=nrow(d)/2); d$z<-d$B+rep(c(-.01,.01),each=nrow(d)/2)
  f<-list(y=mix_fit("y",d,sp,"scheffe_linear"),z=mix_fit("z",d,sp,"scheffe_linear"))
  op<-mix_multiopt(f,goals=c(y="maximize",z="maximize"),settings=list(y=list(low=0,high=1),z=list(low=0,high=1)),resolution=3,random_candidates=0)
  m<-mix_spatial_mesh(op,"desirability",resolution=3)
  expect_equal(m$values,sqrt(pmax(m$nodes$A,0)*pmax(m$nodes$B,0)),tolerance=1e-8)
})
