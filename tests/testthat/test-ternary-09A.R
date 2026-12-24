test_that("polygon mesh covers feasible region without crossing bounds", {
  sp <- mix_spec(c("A","B","C"),lower=c(.12,.1,.2),upper=c(.65,.6,.7),A=matrix(c(1,-1,0),1),b=.25)
  m <- mixRSMflow:::.mix_ternary_mesh(sp,4)
  expect_equal(nrow(m$faces),nrow(m$boundary)*16)
  expect_equal(rowSums(m$nodes),rep(1,nrow(m$nodes)),tolerance=1e-10)
  expect_true(all(apply(m$nodes,1,mixRSMflow:::.mix_feasible,spec=sp)))
  xy <- mixRSMflow:::.mix_barycentric_xy(m$nodes)
  z <- 2+xy$.x-xy$.y
  levels <- seq(min(z),max(z),length.out=6)
  bands <- mixRSMflow:::.mix_ternary_layers(xy,z,m$faces,levels,TRUE)
  area <- function(d) abs(sum(d$.x*d$.y[c(2:nrow(d),1)]-d$.y*d$.x[c(2:nrow(d),1)]))/2
  expect_equal(sum(vapply(split(bands,bands$.group),area,numeric(1))),area(mixRSMflow:::.mix_barycentric_xy(m$boundary)),tolerance=1e-9)
  seg <- mixRSMflow:::.mix_ternary_layers(xy,z,m$faces,levels[-c(1,6)],FALSE)
  expect_gt(nrow(seg),0)
  expect_equal(2+seg$.x-seg$.y,seg$.level,tolerance=1e-10)
  expect_equal(2+seg$.xend-seg$.yend,seg$.level,tolerance=1e-10)
})

test_that("ternary plots build with explicit settings and finite legends", {
  sp <- mix_spec(c("A","B","C"),lower=.1,upper=.8)
  d <- mix_design(sp,"simplex_lattice",degree=2)$data
  d <- rbind(d,d); d$y <- 2*d$A+4*d$B+6*d$C+rep(c(-.1,.1),each=nrow(d)/2)
  f <- mix_fit("y",d,sp,"scheffe_linear")
  for(tp in c("ternary_contour","ternary_filled","mean_se","prediction_variance","ternary_points")) {
    p <- mix_plot(f,tp,resolution=3,language="pt",show_design=TRUE)
    expect_s3_class(p,"ggplot")
    expect_no_error(ggplot2::ggplot_build(p))
  }
  expect_error(mixRSMflow:::.mix_ternary_mesh(mix_spec(c("A","B","C"),lower=c(.2,0,0),upper=c(.2,1,1)),4),"two-dimensional")
})
