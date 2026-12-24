test_that("amount design conserves physical quantity and supports crossed polynomial", {
  sp <- mix_spec(c("A","B","C"),total=100)
  d <- mix_design(sp,"mixture_amount",amount=c(1,2,3),base_type="simplex_lattice",degree=2)
  expect_equal(rowSums(d$data[c("A_amount","B_amount","C_amount")]),d$data$.amount)
  expect_error(mix_design(sp,"mixture_amount",amount=c(0,1)),"positive")
  expect_error(mix_design(sp,"mixture_amount",amount=c(1,1)),"Unique")
  sp <- mix_spec(c("A","B","C"))
  d <- mix_design(sp,"mixture_amount",amount=c(1,2,3),base_type="simplex_lattice",degree=2)$data
  d <- d[rep(seq_len(nrow(d)),each=2),]; d$y <- with(d, A+2*B+3*C+A*B+.amount*A+.amount^2*C)+rep(c(-.01,.01),nrow(d)/2)
  fit <- mix_fit_amount("y",d,sp)
  expect_equal(ncol(fit$X),18L)
  expect_equal(mix_predict(fit,data.frame(A=.2,B=.3,C=.5,.amount=2))$.prediction, .2+.6+1.5+.06+.4+2,tolerance=1e-8)
})
test_that("fixed within-group profiles preserve category ratios and aliasing", {
  sp <- mix_spec(c("A","B","C","D"))
  d <- mix_categorized_design(sp,list(g1=c("A","B"),g2=c("C","D")),
    category_totals=matrix(c(.2,.8,.5,.5),ncol=2,byrow=TRUE),within_mix=list(g1=c(B=.3,A=.7)))
  expect_equal(d$data$A/(d$data$A+d$data$B),rep(.7,nrow(d$data)))
  expect_false(mix_estimability(d,model="scheffe_linear")$full_rank)
  expect_error(mix_categorized_design(sp,list(g1=c("A","B"),g2=c("C","D")),within_mix=list(g1=c(.2,.3))),"sum to one")
})
test_that("whole plots are independent and contiguous in complete blocks", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_split_plot_design(sp,list(temp=c(20,40),speed=c(1,2)),"temp",blocks=3,whole_plot_reps=2,seed=2)$data
  expect_equal(nrow(d),168L)
  expect_equal(length(unique(d$.whole_plot)),12L)
  expect_equal(length(rle(d$.whole_plot)$lengths),12L)
  expect_true(all(table(d$.whole_plot)==14L))
  expect_true(all(vapply(split(d$temp,d$.whole_plot),function(x) length(unique(x))==1L,logical(1))))
})
test_that("trace slopes and contrasts are in original proportion units", {
  sp <- mix_spec(c("A","B","C"),lower=.1)
  d <- mix_design(sp,"simplex_lattice",degree=3)$data; d <- d[rep(seq_len(nrow(d)),each=2),]
  d$y <- with(d, A+2*B+4*C)+rep(c(-.01,.01),nrow(d)/2)
  fit <- mix_fit("y",d,sp,model="scheffe_linear")
  for (dir in c("cox","piepel")) {
    e <- mix_effects(fit,type=dir,component="A",reference=c(A=.3,B=.3,C=.4),n=20)
    expect_equal(unname(e$direction[1]),1)
    expect_equal(sum(e$direction),0,tolerance=1e-10)
    expect_equal(e$local_slope, sum(e$direction*c(1,2,4)),tolerance=1e-8)
    expect_equal(e$path$.effect_se[e$path$.delta==0],0)
    expect_equal(e$total_effect_response, e$local_slope*diff(e$limits),tolerance=1e-8)
  }
  rg <- mix_region(sp,type="sphere",radius=.05)
  f2 <- fit; f2$spec <- rg
  e <- mix_effects(f2,component="A")
  expect_equal(max(abs(e$limits))*sqrt(sum(e$direction^2)),.05,tolerance=1e-6)
})
test_that("mixed models reject singular fixed basis and expose covariance diagnostics", {
  skip_if_not_installed("lme4")
  sp <- mix_spec(c("A","B","C"))
  d <- mix_split_plot_design(sp,list(temp=c(1,2)),"temp",blocks=5,whole_plot_reps=2)$data
  set.seed(17); u <- rnorm(length(unique(d$.whole_plot))); d$y <- with(d,A+2*B+3*C+temp+u[.whole_plot]+rnorm(nrow(d),sd=.3))
  f <- mix_fit_mixed("y",d,sp,random="(1|.whole_plot)",model="scheffe_linear",process="temp",process_order=1)
  expect_true(is.data.frame(mix_variance_components(f)$components))
  expect_true(all(is.finite(mix_predict(f,interval="confidence")$.se_link)))
  expect_error(mix_predict(f,interval="prediction"),"confidence")
})
