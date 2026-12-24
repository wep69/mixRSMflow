# Fixtures deliberately isolate decision calculations from fitting.
compromise_fixture <- function() {
  structure(list(candidate_results=data.frame(A=c(1,.5,0,.5,.25,.75),
    quality=c(10,7,4,7,5,99),cost_response=c(9,5,2,5,8,0),
    .cost=c(6,4,2,4,5,0),feasible=c(TRUE,TRUE,TRUE,TRUE,TRUE,FALSE)),
    goals=c(quality="maximize",cost_response="minimize"),
    settings=list(quality=list(),cost_response=list())),class="mix_multiopt")
}
test_that("Pareto retains duplicates and respects feasibility and cost", {
  x <- mix_compromise(compromise_fixture(),include_cost=TRUE)
  expect_equal(x$pareto$.candidate_id,1:4)
  expect_false(x$global_certificate)
  expect_equal(x$selected$ideal_distance,c(2L,4L))
  expect_equal(x$selected$topsis,3L)
  expect_equal(x$selected$loss,3L)
})
test_that("epsilon bounds, targets, and no-candidate status are explicit", {
  f <- compromise_fixture()
  x <- mix_compromise(f,include_cost=TRUE,epsilon=c(.cost=-4),primary="quality")
  expect_equal(x$epsilon_selected,c(2L,4L))
  z <- mix_compromise(f,epsilon=c(quality=100),primary="quality")
  expect_equal(z$status,"no_candidate_passes_epsilon")
  expect_length(z$epsilon_selected,0)
  f$goals["quality"] <- "target"; f$settings$quality$target <- 7
  expect_equal(mix_compromise(f)$pareto$.candidate_id,c(2L,3L,4L))
})
test_that("weight sensitivity retains ties and excludes constants", {
  f <- compromise_fixture()
  W <- rbind(c(quality=99,cost_response=1),c(quality=1,cost_response=99))
  x <- mix_compromise(f,weight_scenarios=W)
  expect_equal(x$sensitivity$candidate_id[x$sensitivity$method=="loss"],c(1L,3L))
  f$candidate_results$quality <- 1; f$candidate_results$cost_response <- 1
  x <- mix_compromise(f)
  expect_equal(x$selected$topsis,1:5)
  expect_true(all(x$candidates$.topsis==1))
  expect_true(all(!x$normalization$active))
  expect_error(mix_compromise(f,weights=c(quality=0,cost_response=1)),"positive")
})
test_that("lexicographic front equals brute-force exact dominance", {
  set.seed(1707)
  Z <- matrix(sample(0:4,180,replace=TRUE),ncol=3)
  brute <- which(!vapply(seq_len(nrow(Z)),function(i) any(vapply(seq_len(nrow(Z)),function(j) all(Z[j,]>=Z[i,]) && any(Z[j,]>Z[i,]),logical(1))),logical(1)))
  expect_equal(mixRSMflow:::.mix_nondominated(Z),brute)
})
test_that("compromise integrates with fitted multiresponse objects", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_demo_data("multiresponse",n_rep=2,seed=23)
  f <- mix_multi_fit(c("quality","stability"),d,sp,model="scheffe_quadratic")
  op <- mix_multiopt(f,c(quality="maximize",stability="maximize"),
    list(quality=list(low=min(d$quality),high=max(d$quality)),stability=list(low=min(d$stability),high=max(d$stability))),
    resolution=4,random_candidates=0,costs=c(A=1,B=2,C=3),compute_pareto=FALSE)
  cp <- mix_compromise(op,include_cost=TRUE)
  expect_true(nrow(cp$pareto)>0)
  expect_true(all(cp$pareto$feasible))
  expect_equal(unname(rowSums(cp$pareto[c("A","B","C")])),rep(1,nrow(cp$pareto)))
})
