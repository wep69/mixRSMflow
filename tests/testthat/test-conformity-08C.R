.conformity_fixture <- function() {
  sp <- mix_spec(c("A","B","C"))
  d <- as.data.frame(diag(3)[rep(1:3,each=5),]); names(d) <- c("A","B","C")
  e <- rep(c(-2,-1,0,1,2)/10,3)
  d$y1 <- 2*d$A+5*d$B+3*d$C+e
  d$y2 <- 2*d$y1+1
  f <- mix_multi_fit(c("y1","y2"),d,sp,model="scheffe_linear")
  mix_multiopt(f,c(y1="maximize",y2="maximize"),
    list(y1=list(low=0,high=6),y2=list(low=0,high=13)),
    constraints=list(y1=c(min=3.1),y2=c(min=7.2)),
    costs=c(A=1,B=3,C=2),objective="cost",resolution=4,
    random_candidates=0,compute_pareto=FALSE)
}
test_that("joint probabilities and predictive SD respect dependence", {
  op <- .conformity_fixture(); set.seed(9); old <- .Random.seed
  z <- suppressWarnings(mix_conformity(op,B=100,seed=19,pareto=TRUE,include_cost=TRUE))
  expect_identical(.Random.seed,old)
  a <- subset(z$marginal,response=="y1"); b <- subset(z$marginal,response=="y2")
  expect_equal(a$mean_probability,b$mean_probability)
  expect_equal(a$future_probability,b$future_probability)
  expect_equal(z$map$future_probability,a$future_probability)
  expect_equal(a$future_sd^2,a$mean_se^2+z$bootstrap$residual_covariance[1,1],tolerance=1e-9)
  expect_true(all(z$map$near_optimum_frequency<=z$map$feasible_frequency))
  expect_true(all(z$map$pareto_frequency<=z$map$feasible_frequency))
  expect_equal(sum(z$map$optimum_frequency),z$bootstrap$feasible/z$bootstrap$successful)
  expect_equal(z$map$future_mcse,sqrt(z$map$future_probability*(1-z$map$future_probability)/z$diagnostics$evaluated))
  expect_true(all(z$risk_selected$future_probability>=.95))
  z2 <- suppressWarnings(mix_conformity(op,B=100,seed=19,pareto=TRUE,include_cost=TRUE))
  expect_identical(z$map,z2$map)
  expect_s3_class(mix_plot(z,type="future_probability"),"ggplot")
  expect_s3_class(mix_plot(z,type="mean_se",response="y1"),"ggplot")
})
test_that("infeasible refits still contribute to conformity, absent support is explicit", {
  op <- .conformity_fixture(); op$limits["y1","min"] <- 100
  z <- suppressWarnings(mix_conformity(op,B=12,type="mean",pareto=TRUE))
  expect_equal(z$diagnostics$evaluated,12)
  expect_equal(z$diagnostics$feasible_replicates,0)
  expect_true(all(z$map$mean_probability==0))
  expect_true(all(is.na(z$map$future_probability)))
  expect_true(all(is.na(z$map$near_given_feasible_rep)))
  expect_equal(nrow(z$risk_selected),0)
  expect_identical(z$risk_status,"no_candidate_passes_probability")
  op$limits[,1] <- -Inf; op$limits[,2] <- Inf
  expect_error(mix_conformity(op,B=5),"explicit finite")
})
