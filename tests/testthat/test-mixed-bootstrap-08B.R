.mixed_boot_fixture <- function() {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_split_plot_design(sp,list(temp=c(40,60)),"temp",blocks=10,whole_plot_reps=2,base_type="simplex_lattice",degree=1,seed=45)$data
  set.seed(81)
  b <- rnorm(max(d$.block),sd=1.5); w <- rnorm(max(d$.whole_plot),sd=.9)
  d$y <- with(d,4*A+6*B+8*C+.03*temp+b[.block]+w[.whole_plot]+rnorm(nrow(d),sd=.35))
  f <- mix_fit_mixed("y",d,sp,random="(1|.block)+(1|.whole_plot)",model="scheffe_linear",process="temp",process_order=1)
  nd <- data.frame(A=c(1,0,0,.5),B=c(0,1,0,.5),C=c(0,0,1,0),temp=50)
  list(f=f,nd=nd)
}
test_that("whole-cluster cases preserve subplots and renew nested identities", {
  d <- data.frame(block=rep(1:3,each=4),plot=rep(1:6,each=2),sub=rep(1:2,6))
  set.seed(4)
  z <- mixRSMflow:::.mix_cluster_sample(d,c("block","plot"))
  expect_equal(nrow(z$data),12)
  expect_equal(length(unique(z$data$block)),3)
  expect_equal(length(unique(z$data$plot)),6)
  expect_true(all(table(z$data$plot)==2))
  expect_true(all(vapply(split(z$data$block,z$data$plot),function(x) length(unique(x))==1L,logical(1))))
})
test_that("mixed bootstrap preserves RNG and reports fixed effects and variance components", {
  skip_if_not_installed("lme4")
  z <- .mixed_boot_fixture(); set.seed(99); before <- .Random.seed
  for (m in c("parametric","cluster")) {
    args <- if(m=="cluster") c(".block",".whole_plot") else NULL
    b <- suppressWarnings(mix_mixed_bootstrap(z$f,B=12,method=m,groups=args,newdata=z$nd,candidates=z$nd,seed=4,min_success=.5))
    expect_identical(.Random.seed,before)
    expect_equal(nrow(b$status),12)
    expect_equal(b$successful,sum(b$status$status %in% c("ok","no_feasible_candidate")))
    expect_gt(b$successful,2)
    expect_equal(sum(b$selection$count),b$feasible)
    good <- b$status$status=="ok"
    expect_equal(rowSums(b$optimum_draws[good,1:3,drop=FALSE]),rep(1,sum(good)),tolerance=1e-8)
    expect_equal(b$prediction_draws[good,4],rowMeans(b$prediction_draws[good,1:2,drop=FALSE]),tolerance=1e-8)
    expect_true(all(b$variance_draws[good,]>=0))
  }
})
test_that("infeasible optima do not discard successful mixed refits", {
  skip_if_not_installed("lme4")
  z <- .mixed_boot_fixture()
  b <- suppressWarnings(mix_mixed_bootstrap(z$f,B=8,candidates=z$nd,response_bounds=c(1e6,Inf),seed=12))
  expect_gt(b$successful,0)
  expect_equal(b$feasible,0)
  expect_true(all(is.na(b$optimum_draws)))
  expect_true(any(is.finite(b$coefficient_draws)))
  expect_error(mix_mixed_bootstrap(z$f,B=3,method="cluster",groups=c(".whole_plot",".block")),"Crossed")
  bad <- z$nd; bad$A[1] <- 2
  expect_error(mix_mixed_bootstrap(z$f,B=3,candidates=bad),"violate")
})

test_that("bootstrap rate diagnostics have explicit denominators", {
  rate <- mixRSMflow:::.mix_mixed_boot_rate
  z <- rate(c(TRUE,FALSE,TRUE,FALSE),c(TRUE,TRUE,FALSE,FALSE),"test")
  expect_equal(z$count,1)
  expect_equal(z$denominator,2)
  expect_equal(z$rate,.5)
  expect_equal(z$mcse,sqrt(.25/2))
  empty <- rate(c(TRUE,FALSE),c(FALSE,FALSE),"empty")
  expect_equal(empty$denominator,0)
  expect_true(is.na(empty$rate))
  expect_true(is.na(empty$mcse))
})
test_that("PSOCK and serial use the same replicate seeds and draws", {
  skip_if_not_installed("lme4")
  # Explicit opt-in for environments that can launch local processes.
  skip_if(Sys.getenv("MIXRSMFLOW_TEST_PSOCK") != "true", "Opt-in PSOCK integration test")
  z <- .mixed_boot_fixture()
  for (m in c("parametric","cluster")) {
    groups <- if(m=="cluster") c(".block",".whole_plot") else NULL
    set.seed(117); before <- .Random.seed
    a <- suppressWarnings(mix_mixed_bootstrap(z$f,B=8,method=m,groups=groups,newdata=z$nd,candidates=z$nd,seed=3,workers=1))
    b <- suppressWarnings(mix_mixed_bootstrap(z$f,B=8,method=m,groups=groups,newdata=z$nd,candidates=z$nd,seed=3,workers=2))
    expect_identical(.Random.seed,before)
    expect_identical(a$replicate_seeds,b$replicate_seeds)
    expect_identical(a$status$status,b$status$status)
    expect_identical(a$status$stage,b$status$stage)
    expect_identical(a$cluster_draws,b$cluster_draws)
    expect_equal(a$coefficient_draws,b$coefficient_draws,tolerance=1e-7)
    expect_equal(a$variance_draws,b$variance_draws,tolerance=1e-7)
    expect_equal(a$prediction_draws,b$prediction_draws,tolerance=1e-7)
    expect_equal(a$diagnostics,b$diagnostics)
  }
})
