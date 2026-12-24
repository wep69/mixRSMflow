test_that("Becker full models have the expected terms and degree-one homogeneity", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_design(sp,"simplex_centroid")$data
  sp2 <- mix_spec(c("A","B","C"),total=2)
  d2 <- d; d2[c("A","B","C")] <- 2*d[c("A","B","C")]
  for(m in c("becker_h1","becker_h2","becker_h3")) {
    X <- mix_basis(d,sp,m,becker_order=Inf)
    expect_equal(ncol(X),7L)
    expect_equal(as.numeric(mix_basis(d2,sp2,m,becker_order=Inf)),2*as.numeric(X))
    expect_true(all(is.finite(X)))
    expect_equal(ncol(mix_basis(d,sp,m)),6L)
  }
})
test_that("Cox restrictions and predictions agree with Scheffe", {
  sp <- mix_spec(c("A","B","C")); d <- mix_design(sp,"simplex_lattice",degree=3)$data
  d$y <- 2*d$A+3*d$B+4*d$C+5*d$A*d$B-2*d$B*d$C
  s <- c(.2,.3,.5)
  f <- mix_fit("y",d,sp,model="cox_quadratic",reference=s)
  g <- mix_fit("y",d,sp,model="scheffe_quadratic")
  co <- mix_cox_coefficients(f)
  expect_equal(co$linear_constraint,0,tolerance=1e-10)
  expect_equal(unname(co$quadratic_constraint),rep(0,3),tolerance=1e-10)
  Z <- as.matrix(d[sp$components])
  expect_equal(unname(co$intercept+drop(Z%*%co$linear)+rowSums((Z%*%co$quadratic)*Z)),unname(g$fitted),tolerance=1e-10)
  expect_error(mix_basis(d,mix_spec(c("A","B","C"),lower=.1),"cox_linear",reference=c(.05,.45,.5)),"reference")
})
test_that("linear restrictions equal refitting and IMSE uses supplied weights", {
  sp <- mix_spec(c("A","B","C")); d <- mix_design(sp,"simplex_lattice",degree=3)$data
  d$y <- 2*d$A+3*d$B+4*d$C+5*d$A*d$B+sin(seq_len(nrow(d)))/10
  f <- mix_fit("y",d,sp); keep <- setdiff(names(coef(f)),"B:C")
  g <- mix_fit("y",d,sp,terms=keep)
  C <- matrix(as.numeric(names(coef(f))=="B:C"),1)
  h <- mix_linear_hypothesis(f,C,integration=d,integration_weights=seq_len(nrow(d)))
  expect_equal(unname(h$coefficients[keep]),unname(coef(g)),tolerance=1e-9)
  expect_equal(drop(C%*%h$coefficients),0,tolerance=1e-9)
  F <- (sum(g$residuals^2)-sum(f$residuals^2))/f$dispersion
  expect_equal(h$test$F,F,tolerance=1e-8)
  expect_equal(h$imse$restricted,h$imse$variance_restricted+h$imse$squared_bias_plugin)
  expect_s3_class(mix_reduce(f,criterion="imse",integration=d,max_steps=1),"mix_reduction")
  expect_error(mix_linear_hypothesis(f,rbind(C,C)),"independent")
})
test_that("factorial process basis crosses without structural aliases", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_design(sp,"mixture_process",base_type="simplex_lattice",degree=2,process=list(z1=c(-1,1),z2=c(-1,1),z3=c(-1,1)))$data
  X <- mix_basis(d,sp,"scheffe_quadratic",process=c("z1","z2","z3"),process_order="factorial",mixture_process=TRUE)
  expect_equal(ncol(X),48L); expect_equal(qr(X)$rank,48L)
  expect_true("proc:z1:z2:z3" %in% colnames(X))
  expect_equal(as.numeric(mix_basis(d[1,,drop=FALSE],sp,"scheffe_quadratic",process=c("z1","z2","z3"),process_order="factorial",mixture_process=TRUE)),as.numeric(X[1,]))
  expect_error(mix_design(sp,"mixture_process",process=list(z=c(1,1))),"unique")
  expect_true("proc:z1" %in% mixRSMflow:::.mix_term_parents("proc:z1:z2",colnames(X)))
  expect_true("A:B" %in% mixRSMflow:::.mix_term_parents("A:B*proc:z1",colnames(X)))
})
test_that("deleted studentized residuals agree with lm", {
  sp <- mix_spec(c("A","B","C")); d <- mix_design(sp,"simplex_lattice",degree=4)$data
  d$y <- 3*d$A+4*d$B+5*d$C+sin(seq_len(nrow(d)))
  f <- mix_fit("y",d,sp,model="scheffe_linear")
  g <- lm(y~0+A+B+C,data=d)
  expect_equal(unname(mix_diagnose(f)$observations$studentized_deleted),unname(rstudent(g)),tolerance=1e-8)
})
test_that("quadratic log ratios and ordinary ratios have complete polynomial bases", {
  sp <- mix_spec(c("A","B","C"),lower=.05)
  d <- mix_design(sp,"simplex_lattice",degree=4)$data
  for(m in c("ratio_quadratic","logcontrast_quadratic")) {
    X <- mix_basis(d,sp,m)
    expect_equal(ncol(X),6L)
    expect_equal(qr(X)$rank,6L)
  }
  expect_error(mix_basis(data.frame(A=0,B=.5,C=.5),mix_spec(c("A","B","C")),"logcontrast_quadratic"),"positive")
})
