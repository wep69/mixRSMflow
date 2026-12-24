.opt_fixture <- function(total=1) {
  sp <- mix_spec(c("A","B","C"),total=total)
  d <- mix_design(sp,"simplex_lattice",degree=3)$data
  d <- d[rep(seq_len(nrow(d)),each=2),]
  d$y <- with(d, 4*A/total+10*B/total+7*C/total)
  d$y <- d$y+rep(c(-.02,.02),nrow(d)/2)
  list(sp=sp,fit=mix_fit("y",d,sp,"scheffe_linear"))
}
test_that("cost respects response bounds and units", {
  for(total in c(1,100)) {
    f <- .opt_fixture(total)$fit
    a <- mix_optimize(f,goal="cost",costs=c(C=4,A=1,B=3),amount=2,
      response_bounds=c(8,Inf),grid_resolution=5,random_candidates=0,n_starts=2,max_iter=3)
    expect_equal(sum(a$composition),total,tolerance=1e-7)
    expect_equal(unname(a$composition/total),c(1/3,2/3,0),tolerance=1e-5)
    expect_equal(a$cost,14/3,tolerance=1e-5)
    expect_gte(a$prediction,8-1e-7)
    expect_false(a$search$global_certificate)
    expect_error(mix_optimum_ci(a,B=3),"not implemented")
  }
})
test_that("hybrid improves a coarse grid at an interior optimum", {
  sp <- mix_spec(c("A","B","C"),lower=c(.05,.05,.05),upper=c(.9,.9,.9))
  d <- mix_design(sp,"simplex_lattice",degree=4)$data
  d <- d[rep(seq_len(nrow(d)),each=2),]
  d$y <- with(d,10-(A-.27)^2-2*(B-.31)^2-3*(C-.42)^2)+rep(c(-.01,.01),nrow(d)/2)
  f <- mix_fit("y",d,sp)
  g <- mix_optimize(f,method="grid",grid_resolution=3,random_candidates=0)
  set.seed(99); old <- .Random.seed
  h <- mix_optimize(f,grid_resolution=3,random_candidates=0,n_starts=2,max_iter=15)
  expect_identical(.Random.seed,old)
  expect_gte(h$prediction,g$prediction)
  expect_equal(unname(h$composition),c(.27,.31,.42),tolerance=2e-3)
  expect_true(all(h$near_optimal$.prediction<=h$prediction+1e-7))
})
test_that("invalid and unsupported specifications are explicit", {
  f <- .opt_fixture()$fit
  expect_error(mix_optimize(f,goal="target",target=NA_real_),"finite")
  expect_error(mix_optimize(f,goal="cost",costs=c(1,2,3)),"named")
  expect_error(mix_optimize(f,response_bounds=c(20,Inf),method="grid",random_candidates=0),"not proof")
  expect_error(mix_optimize(f,response_bounds=c(8,7)),"Invalid")
  expect_error(mix_optimize(f,process_values=c(temperature=25)),"setting")
  expect_equal(mix_optimize(f,method="grid",random_candidates=0,goal="minimize")$prediction,4,tolerance=1e-7)
})
test_that("hybrid attempts restoration for a response equality absent from grid", {
  f <- .opt_fixture()$fit
  a <- mix_optimize(f,goal="cost",costs=c(A=1,B=3,C=4),
    response_bounds=c(8.123,8.123),grid_resolution=3,random_candidates=0,n_starts=2,max_iter=5)
  expect_equal(a$prediction,8.123,tolerance=1e-7)
  expect_equal(a$search$feasible_candidates,0)
  expect_gt(length(a$search$restoration),0)
})
test_that("amount costs use the fixed dose and incompatible settings are rejected", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_design(sp,"mixture_amount",base_type="simplex_lattice",degree=2,amount=c(1,2,3))$data
  d$y <- with(d,4*A+10*B+7*C+.amount)
  f <- mix_fit_amount("y",d,sp,order=1,model="scheffe_linear")
  z <- mix_optimize(f,goal="cost",costs=c(A=1,B=3,C=4),method="grid",random_candidates=0,process_values=c(.amount=2))
  expect_equal(z$amount,2)
  expect_equal(z$cost,2,tolerance=1e-7)
  expect_error(mix_optimize(f,goal="cost",costs=c(A=1,B=3,C=4),amount=3,process_values=c(.amount=2)),"match")
})
