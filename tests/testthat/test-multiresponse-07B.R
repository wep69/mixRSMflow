.multi07b_fixture <- function() {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_design(sp,"simplex_lattice",degree=3)$data
  d <- d[rep(seq_len(nrow(d)),each=2),]
  e <- rep(c(-.01,.01),nrow(d)/2)
  d$y1 <- d$A+e; d$y2 <- d$B-e
  list(f=mix_multi_fit(c("y1","y2"),d,sp,model="scheffe_linear"),
       goals=c(y1="maximize",y2="maximize"),settings=list(y1=list(low=0,high=1),y2=list(low=0,high=1)))
}
test_that("asymmetric desirability is clipped and zero remains zero", {
  f <- getFromNamespace(".mix_desirability","mixRSMflow")
  expect_equal(f(c(-1,0,.25,.5,.75,1,2),"target",0,1,.5,weight_low=2,weight_high=.5),c(0,0,.25,1,sqrt(.5),0,0))
  expect_equal(f(c(-1,0,.25,1,2),"maximize",0,1,weight=.5),c(0,0,.5,1,1))
  expect_equal(f(c(-1,0,.25,1,2),"minimize",0,1,weight=.5),c(1,1,sqrt(.75),0,0))
  g <- getFromNamespace(".mix_multi_geomean","mixRSMflow")
  expect_equal(g(rbind(c(0,1),c(.25,1)),c(.5,.5)),c(0,.5))
})
test_that("weighted hybrid compromise approaches the analytic solution", {
  z <- .multi07b_fixture(); set.seed(123); old <- .Random.seed
  op <- mix_multiopt(z$f,z$goals,z$settings,response_weights=c(y2=1,y1=2),method="hybrid",resolution=3,random_candidates=0,n_starts=2,max_iter=6,compute_pareto=FALSE)
  expect_identical(.Random.seed,old)
  expect_equal(unname(op$composition),c(2/3,1/3,0),tolerance=2e-4)
  expect_equal(op$overall,(2/3)^(2/3)*(1/3)^(1/3),tolerance=1e-6)
  expect_false(op$search$global_certificate)
  expect_true(op$acceptable)
  expect_equal(nrow(op$pareto),0)
})
test_that("cost and overlay respect all constraints", {
  z <- .multi07b_fixture()
  op <- mix_multiopt(z$f,z$goals,z$settings,method="hybrid",objective="cost",costs=c(A=3,B=2,C=1),amount=2,
    constraints=list(y1=c(min=.2),y2=c(min=.3)),resolution=4,random_candidates=0,n_starts=3,max_iter=8,compute_pareto=FALSE)
  expect_equal(unname(op$composition),c(.2,.3,.5),tolerance=2e-4)
  expect_equal(op$cost,3.4,tolerance=5e-4)
  expect_true(all(op$overlay$feasible <= op$overlay$.pass_y1 & op$overlay$feasible <= op$overlay$.pass_y2))
  expect_true(all(op$overlay$.acceptable == (op$overlay$feasible & op$overlay$overall_desirability>0)))
  expect_error(mix_multiopt(z$f,z$goals,z$settings,budget=2),"Budget")
  expect_error(mix_multiopt(z$f,z$goals,z$settings,constraints=list(y1=c(min=.8,max=.2))),"minimum")
})
test_that("budget, desirability and feasibility are distinct", {
  z <- .multi07b_fixture()
  op <- mix_multiopt(z$f,z$goals,z$settings,costs=c(A=3,B=2,C=1),budget=2.5,resolution=4,random_candidates=0,compute_pareto=FALSE)
  expect_lte(op$cost,2.5+1e-7)
  expect_true(any(!op$overlay$.budget_pass))
  expect_true(any(op$overlay$feasible & !op$overlay$.acceptable))
  expect_error(mix_multiopt(z$f,z$goals,z$settings,min_desirability=1,resolution=4,random_candidates=0),"No candidate")
})
test_that("fixed process settings are required and retained", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_design(sp,"mixture_amount",base_type="simplex_lattice",degree=2,amount=c(1,2,3))$data
  d$y1 <- with(d,A+.amount); d$y2 <- with(d,B+.amount)
  f <- list(y1=mix_fit_amount("y1",d,sp,order=1,model="scheffe_linear"),y2=mix_fit_amount("y2",d,sp,order=1,model="scheffe_linear"))
  g <- c(y1="maximize",y2="maximize"); s <- list(y1=list(low=0,high=4),y2=list(low=0,high=4))
  expect_error(mix_multiopt(f,g,s,random_candidates=0),"process_values")
  op <- mix_multiopt(f,g,s,process_values=c(.amount=2),costs=c(A=3,B=2,C=1),resolution=4,random_candidates=0)
  expect_equal(op$amount,2)
  expect_true(all(op$overlay$.amount==2))
  expect_error(mix_multiopt(f,g,s,process_values=c(.amount=2),amount=3,costs=c(A=3,B=2,C=1)),"match")
})
