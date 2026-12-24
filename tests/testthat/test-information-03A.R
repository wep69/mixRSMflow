test_that("normalized information and efficiency are invariant to replication", {
  sp <- mix_spec(c("A","B","C"))
  d <- as.data.frame(diag(3)); names(d) <- sp$components
  e <- rbind(d, c(1/3,1/3,1/3))
  a <- mix_design_eval(d,sp,model="scheffe_linear",evaluation=e)
  b <- mix_design_eval(rbind(d,d),sp,model="scheffe_linear",evaluation=e,reference=d)
  expect_equal(unname(a$measures[c("D","A","I","G","E")]),c(1/3,9,2.5,3,1/3),tolerance=1e-10)
  expect_equal(a$measures,b$measures,tolerance=1e-10)
  expect_equal(b$relative_efficiency,stats::setNames(rep(1,5),c("D","A","I","G","E")),tolerance=1e-10)
  expect_equal(a$prediction_variance,2*b$prediction_variance,tolerance=1e-10)
  expect_equal(a$scaled_prediction_variance,b$scaled_prediction_variance,tolerance=1e-10)
  expect_equal(unname(a$absolute_efficiency),1,tolerance=1e-10)
  expect_equal(unname(a$information),diag(3)/3)
})

test_that("independent integration approximates the analytical simplex moment", {
  sp <- mix_spec(c("A","B","C"))
  d <- as.data.frame(diag(3)); names(d) <- sp$components
  set.seed(55); old <- .Random.seed
  a <- mix_design_eval(d,sp,model="scheffe_linear",integration_n=4000L,integration_seed=12L)
  expect_equal(.Random.seed,old)
  expect_equal(a$evaluation_method,"uniform_rejection")
  expect_lt(abs(a$measures[["I"]]-1.5),5*a$integration_mc_se)
  expect_equal(a$measures[["G"]],3,tolerance=1e-10)
  expect_true(all(a$evaluation$A>0))
  b <- mix_design_eval(d,sp,model="scheffe_linear",integration_n=4000L,integration_seed=12L)
  expect_equal(a$evaluation,b$evaluation)
})

test_that("singular designs and infeasible evaluation are rejected", {
  sp <- mix_spec(c("A","B","C"))
  d <- as.data.frame(diag(3)); names(d) <- sp$components
  expect_error(mix_design_eval(d,sp,model="scheffe_quadratic",evaluation=d),"rank deficient")
  expect_error(mix_design_eval(d,sp,model="scheffe_linear",evaluation=data.frame(A=.7,B=.7,C=0)),"feasible")
  expect_error(mix_design_eval(d,sp,model="scheffe_linear",evaluation=d,tol=0),"tol")
  X <- cbind(c(1,0),c(0,1e-12))
  expect_false(.mix_design_factor(X)$full_rank)
})

test_that("common G support and constant radial bins are handled", {
  sp <- mix_spec(c("A","B","C"))
  d <- as.data.frame(diag(3)); names(d) <- sp$components
  a <- mix_design_eval(d,sp,model="scheffe_linear",evaluation=d)
  expect_gt(nrow(a$vdg),0)
  b <- mix_design_eval(d,sp,model="scheffe_linear",evaluation=d[1,,drop=FALSE])
  expect_equal(nrow(b$vdg),1L)
  expect_equal(b$measures[["G"]],3,tolerance=1e-10)
})

test_that("restricted L-simplex linear predictions retain normalized I and G", {
  sp <- mix_spec(c("A","B","C"),lower=.1)
  d <- as.data.frame(.1+.7*diag(3)); names(d) <- sp$components
  a <- mix_design_eval(d,sp,model="scheffe_linear",integration_n=3000L,integration_seed=17L)
  expect_lt(abs(a$measures[["I"]]-1.5),5*a$integration_mc_se)
  expect_equal(a$measures[["G"]],3,tolerance=1e-10)
  expect_true(all(as.matrix(a$evaluation)>=.1-1e-8))
})
