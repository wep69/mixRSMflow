.joint_fixture <- function(cost=FALSE) {
  sp <- mix_spec(c("A","B","C"))
  d <- as.data.frame(diag(3)[rep(1:3,each=5),]); names(d) <- c("A","B","C")
  e <- rep(c(-2,-1,0,1,2)/10,3)
  d$y1 <- 2*d$A+5*d$B+3*d$C+e
  d$y2 <- 2*d$y1+1
  f <- mix_multi_fit(c("y1","y2"),d,sp,model="scheffe_linear")
  mix_multiopt(f,c(y1="maximize",y2="minimize"),
    list(y1=list(low=0,high=6),y2=list(low=0,high=13)),
    constraints=if(cost) list(y1=c(min=3.1)) else NULL,
    costs=c(A=1,B=3,C=2),objective=if(cost) "cost" else "desirability",
    resolution=4,random_candidates=0,compute_pareto=FALSE)
}
test_that("joint draws preserve exact affine response relationship and RNG", {
  op <- .joint_fixture(); set.seed(77); before <- .Random.seed
  for(m in c("parametric","residual","pairs")) {
    b <- suppressWarnings(mix_multi_bootstrap(op,B=80,method=m,seed=71))
    expect_identical(.Random.seed,before)
    expect_gt(b$successful,2)
    expect_equal(b$fixed_draws[,2],2*b$fixed_draws[,1]+1,tolerance=1e-6)
    expect_equal(rowSums(b$optimum_draws[b$status$status=="ok",1:3,drop=FALSE]),rep(1,b$feasible),tolerance=1e-8)
    expect_equal(sum(b$selection$count),b$feasible)
    expect_equal(b$residual_covariance[1,2],2*b$residual_covariance[1,1],tolerance=1e-8)
  }
})
test_that("cost reoptimization and infeasible draws have explicit accounting", {
  op <- .joint_fixture(TRUE)
  b <- suppressWarnings(mix_multi_bootstrap(op,B=40,method="parametric"))
  good <- b$status$status=="ok"
  expect_true(all(b$optimum_draws[good,"y1"]>=3.1-op$response_tol))
  expect_equal(b$successful,sum(b$status$status %in% c("ok","no_feasible_candidate")))
  op$limits["y1","min"] <- 100
  z <- suppressWarnings(mix_multi_bootstrap(op,B=10,method="parametric"))
  expect_equal(z$feasible,0)
  expect_equal(z$successful,10)
  expect_true(all(z$status$status=="no_feasible_candidate"))
  expect_true(all(is.na(z$optimum_draws)))
  expect_true(all(is.finite(z$fixed_draws)))
})
test_that("unaligned source rows and invalid inputs are rejected", {
  op <- .joint_fixture(); op$fits[[2]]$data <- op$fits[[2]]$data[15:1,]
  expect_error(mix_multi_bootstrap(op,B=5),"identical source data")
  expect_error(mix_multi_bootstrap(.joint_fixture(),B=1),"integer")
})
