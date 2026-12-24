.binary_decision_fixture <- function(total=1) {
  sp <- mix_spec(c("A","B"),total=total,lower=c(.1,.2)*total,upper=c(.8,.9)*total,A=matrix(c(1,-1),1),b=.4*total)
  x <- rep(seq(.1,.7,length.out=7),each=2); e <- rep(c(-.1,.1),7)
  d <- data.frame(A=x*total,B=(1-x)*total,y=2+8*x-6*x^2+e,z=1+3*x+e/2)
  f <- mix_fit("y",d,sp,"scheffe_quadratic")
  mf <- mix_multi_fit(c("y","z"),d,sp,model="scheffe_quadratic")
  op <- mix_multiopt(mf,c(y="maximize",z="minimize"),list(y=list(low=2,high=5),z=list(low=1,high=4)),
    constraints=list(y=c(min=3)),costs=c(A=3,B=1),resolution=12,random_candidates=0)
  list(sp=sp,fit=f,multi=op)
}
test_that("binary economic and near-optimum data preserve the fitted optimum", {
  f <- .binary_decision_fixture(); op <- mix_optimize(f$fit,goal="cost",costs=c(A=3,B=1),amount=2,response_bounds=c(3,Inf),method="grid",grid_resolution=21,random_candidates=0)
  a <- mix_binary_decision_data(op,"binary_cost",resolution=51)
  expect_equal(a$data$.value,2*(1+2*a$data$.x),tolerance=1e-9)
  expect_equal(a$marker$.value,op$cost)
  expect_equal(a$marker$.x,unname(op$composition["A"]))
  n <- mix_binary_decision_data(op,"binary_near_optimum")
  expect_equal(sort(n$info$near$.x),sort(op$near_optimal$A))
  expect_equal(n$info$near$.value,op$near_optimal$.prediction)
  for(tp in c("binary_optimum","binary_cost","binary_near_optimum")) expect_no_error(ggplot2::ggplot_build(mix_plot(op,tp)))
  expect_no_error(ggplot2::ggplot_build(mix_plot(op)))
})
test_that("finite multiresponse support, joint overlay and Pareto are preserved", {
  op <- .binary_decision_fixture()$multi; tab <- op$candidate_results
  a <- mix_binary_decision_data(op,"binary_desirability"); q <- a$data[a$data$.series=="Global (D)",]
  expect_equal(q$.value,tab$overall_desirability[order(tab$A)])
  a <- mix_binary_decision_data(op,"binary_overlay"); q <- a$data[a$data$.series=="Joint",]
  expect_equal(q$.value,as.integer(tab$feasible[order(tab$A)]))
  a <- mix_binary_decision_data(op,"binary_pareto")
  expect_equal(sort(a$data$.x[a$data$.value==1]),sort(op$pareto$A))
  expect_true(all(a$data$.feasible[a$data$.value==1]))
  expect_no_error(mix_binary_decision_data(op,"binary_pareto",include_cost=TRUE))
  for(tp in c("binary_optimum","binary_cost","binary_desirability","binary_overlay","binary_pareto")) expect_no_error(ggplot2::ggplot_build(mix_plot(op,tp)))
  expect_no_error(ggplot2::ggplot_build(mix_plot(op,"overlay")))
  p <- op; p$candidate_results$B[1] <- 2
  expect_error(mix_binary_decision_data(p,"binary_overlay"),"outside")
})
test_that("bootstrap bands align to original rows and distributions keep finite draws", {
  f <- .binary_decision_fixture(); nd <- mix_binary_data(f$fit,21)$compositions[21:1,]
  b <- mix_bootstrap(f$fit,B=30,method="parametric",newdata=nd,goal="maximize",seed=13)
  a <- mix_binary_decision_data(b,"binary_bootstrap")
  q <- b$intervals[b$intervals$estimand=="mean_prediction",]
  expect_equal(a$data$.value,q$estimate[order(nd$A)])
  expect_equal(a$data$.lower,q$lower[order(nd$A)])
  expect_no_error(ggplot2::ggplot_build(mix_plot(b,"binary_bootstrap")))
  a <- mix_binary_decision_data(b,"binary_optimum_density")
  expect_equal(a$info$successful,b$successful)
  expect_equal(sort(a$data$.x),sort(b$draws[,"optimum_composition:A"]))
  for(ds in c("histogram","ecdf")) expect_no_error(ggplot2::ggplot_build(mix_plot(b,"binary_optimum_density",distribution=ds)))
  old <- b; old$spec <- NULL; old$binary_fixed_offset <- NULL
  expect_error(mix_binary_decision_data(old,"binary_bootstrap"),"original mix_spec")
  expect_true(mix_binary_decision_data(old,"binary_bootstrap",spec=f$sp)$info$offset_unverified)
  b$binary_fixed_offset <- FALSE
  expect_error(mix_binary_decision_data(b,"binary_bootstrap"),"fixed offset")
})
test_that("conformity and selection denominators are distinct", {
  op <- .binary_decision_fixture()$multi
  c <- suppressWarnings(mix_conformity(op,B=25,pareto=TRUE,seed=7))
  a <- mix_binary_decision_data(c,"binary_conformity",quantity="mean_probability")
  expect_equal(a$data$.value,c$map$mean_probability[order(c$map$A)])
  expect_equal(a$info$denominator,c$diagnostics$evaluated)
  m <- mix_binary_decision_data(c,"binary_conformity",response="y",quantity="future_probability")
  q <- c$marginal[c$marginal$response=="y",]
  expect_equal(m$data$.value,q$future_probability[match(c$map$candidate_id[order(c$map$A)],q$candidate_id)])
  a <- mix_binary_decision_data(c,"binary_stability",quantity="near_given_feasible_rep")
  expect_equal(a$info$denominator,c$diagnostics$feasible_replicates)
  b <- c$bootstrap
  a <- mix_binary_decision_data(b,"binary_stability",quantity="frequency_attempted")
  expect_equal(sum(a$data$.value),b$feasible/b$B)
  expect_no_error(ggplot2::ggplot_build(mix_plot(c)))
  expect_no_error(ggplot2::ggplot_build(mix_plot(c,"pareto_frequency")))
  expect_no_error(ggplot2::ggplot_build(mix_plot(b,"binary_stability")))
  expect_no_error(ggplot2::ggplot_build(mix_plot(b,"binary_optimum_density")))
})
