test_that("audit and capability filters retain their documented structure", {
  sp <- mix_spec(c("A", "B", "C"))
  d <- mix_design(sp, "simplex_lattice", degree = 3)
  a <- mix_audit_trail(d)
  expect_named(a, c("step", "time", "details"))
  expect_equal(nrow(mix_audit_trail(list())), 0)
  all <- mix_capabilities()
  expect_true(nrow(all) > 0)
  expect_true(all(mix_capabilities(module = "design")$module == "design"))
  expect_equal(nrow(mix_capabilities(module = "unknown")), 0)
  expect_true(all(mix_capabilities(tier = "Tier 1")$validation_tier == "Tier 1"))
  expect_false(anyDuplicated(all$capability) > 0)
})
test_that("exact uniform simplex moments and block allocation conserve design", {
  sp <- mix_spec(c("A", "B", "C"))
  m <- mix_moments(sp, rbind(c(0,0,0), c(1,0,0), c(2,0,0), c(1,1,0)), method="exact")
  expect_equal(m$moment, c(1, 1/3, 1/6, 1/12))
  expect_equal(m$mc_se, rep(0,4))
  expect_error(mix_moments(mix_spec(c("A","B"), lower=.1), c(1,0), method="exact"), "unrestricted")
  d <- mix_design(sp, "simplex_lattice", degree=3)
  b <- mix_block_design(d, n_blocks=2, iterations=100, seed=2)
  expect_equal(b$data[sp$components], d$data[sp$components])
  expect_equal(as.integer(table(b$data$.block)), c(5L,5L))
  expect_gte(b$block_diagnostics$objective,0)
  rot <- mix_rotatability(d, bins=4, resolution=8)
  expect_s3_class(rot,"mix_rotatability")
  expect_true(is.finite(rot$score) && rot$score > 0 && rot$score <= 1)
  expect_true(all(rot$bins$mean >= 0))
})
test_that("segmented predictions retain input order and threshold convention", {
  sp <- mix_spec(c("A","B")); x <- rep(seq(0,1,by=.1),each=2)
  d <- data.frame(A=x,B=1-x,y=ifelse(x<=.5, 2+3*x, 5-x)+rep(c(-.1,.1),11))
  f <- mix_segmented_fit("y",d,sp,split_component="A",cut=.5,model_left="scheffe_linear")
  nd <- data.frame(A=c(.9,.2,.5,.8),B=c(.1,.8,.5,.2))
  z <- mix_predict_segmented(f,nd,interval="confidence")
  expect_equal(z$.prediction, c(4.1,2.6,3.5,4.2), tolerance=1e-8)
  expect_false(f$continuity_constrained)
  expect_equal(z,predict(f,nd,interval="confidence"))
})
test_that("prediction PCA and publication theme are usable", {
  sp <- mix_spec(c("A","B","C")); d <- mix_demo_data("multiresponse",n_rep=2,seed=16)
  f <- mix_multi_fit(c("quality","stability"),d,sp)
  b <- mix_biplot(f,resolution=6,plot=TRUE)
  expect_s3_class(b,"mix_biplot")
  expect_equal(sum(b$explained_variance),1)
  expect_equal(unname(rowSums(b$scores[sp$components])),rep(1,nrow(b$scores)),tolerance=1e-8)
  expect_no_error(ggplot2::ggplot_build(b$plot + mix_graphics_theme(base_size=12)))
})
test_that("optional Bayesian adapters validate inputs and recommendations", {
  if (!requireNamespace("brms",quietly=TRUE)) {
    expect_error(mix_fit_bayes("y",data.frame()),"brms")
  } else {
    expect_error(mix_fit_bayes("y",data.frame()),"mix_spec")
  }
  if (!requireNamespace("DiceKriging",quietly=TRUE)) {
    expect_error(mix_bo(data.frame(),"y",mix_spec(c("A","B"))),"DiceKriging")
  } else {
    sp <- mix_spec(c("A","B")); d <- data.frame(A=seq(0,1,length.out=9)); d$B <- 1-d$A
    d$y <- sin(d$A*4)+d$A
    b <- mix_bo(d,"y",sp,candidate_n=50,seed=2)
    expect_equal(b$status,"recommendation_only")
    expect_equal(unname(rowSums(b$recommendation[sp$components])),1,tolerance=1e-8)
    expect_equal(nrow(b$data),nrow(d))
  }
})
test_that("Stan fit smoke test is explicitly opt-in", {
  skip_if_not_installed("brms")
  skip_if(Sys.getenv("MIXRSMFLOW_TEST_STAN") != "true", "requires configured Stan toolchain")
  sp <- mix_spec(c("A","B")); d <- data.frame(A=rep(seq(0,1,length.out=6),each=2)); d$B <- 1-d$A
  d$y <- 2*d$A+4*d$B+rep(c(-.1,.1),6)
  # Reduced-iteration smoke fit: posterior ESS/convergence warnings from the
  # intentionally short chains are diagnostic noise here, not fit failures.
  b <- suppressWarnings(mix_fit_bayes("y",d,sp,model="scheffe_linear",brms_args=list(chains=2,iter=500,seed=11,refresh=0)))
  expect_s3_class(b,"mix_fit_bayes")
  expect_equal(length(b$basis_names),2)
  # Smoke test only; not a claim of posterior convergence or calibrated inference.
})

test_that("installed multidisciplinary workflows run end to end", {
  for (script in c("workflow-agronomy-11B.R", "workflow-food-11B.R", "workflow-industrial-11B.R")) {
    path <- system.file("examples",script,package="mixRSMflow")
    expect_true(file.exists(path))
    env <- new.env(parent=globalenv())
    sys.source(path,envir=env)
    expect_true(all(vapply(env$tabs,inherits,logical(1),"mix_table")))
    expect_s3_class(env$p,"ggplot")
    expect_no_error(ggplot2::ggplot_build(env$p))
    if (exists("opt",envir=env,inherits=FALSE)) {
      expect_equal(sum(env$opt$composition),env$sp$total,tolerance=1e-8)
    }
    if (exists("conf",envir=env,inherits=FALSE)) {
      expect_true(all(env$conf$map$future_probability>=0 & env$conf$map$future_probability<=1))
    }
  }
})
