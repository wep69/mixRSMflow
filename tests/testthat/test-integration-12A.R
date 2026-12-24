# Cross-module contracts using independently specified simulated responses.
.integration_binary_12a <- function(total = 1) {
  sp <- mix_spec(c("A", "B"), total = total)
  des <- mix_design(sp, "simplex_lattice", degree = 4)
  runs <- mix_design_runs(des, replicates = 3, randomize = FALSE)
  d <- runs$data
  x <- d$A / total
  # Center residuals separately within each composition, irrespective of row order.
  runs$data$y <- 2 + 8*x - 6*x^2 + c(-.1, 0, .1)[d$.replicate]
  list(spec = sp, runs = runs, fit = mix_fit("y", runs, model = "scheffe_quadratic"))
}

test_that("integration: design, fit, prediction, graphical data and optimum agree in both units", {
  for (total in c(1, 100)) {
    a <- .integration_binary_12a(total)
    expect_equal(nrow(a$runs$data), 15L)
    expect_equal(mix_table(a$runs, "design")$data, a$runs$data)
    expect_true(mix_estimability(a$runs)$full_rank)
    expect_equal(unname(rowSums(a$runs$data[c("A", "B")])), rep(total, 15), tolerance = 1e-9)
    g <- mix_binary_data(a$fit, resolution = 31, interval = "confidence")
    pr <- mix_predict(a$fit, g$compositions, interval = "confidence")
    x <- g$compositions$A / total
    expect_equal(g$grid$.prediction, 2 + 8*x - 6*x^2, tolerance = 1e-8)
    expect_equal(g$grid$.prediction, pr$.prediction, tolerance = 1e-10)
    expect_equal(g$grid$.lower, pr$.lower, tolerance = 1e-10)
    expect_equal(g$grid$.upper, pr$.upper, tolerance = 1e-10)
    opt <- mix_optimize(a$fit, method = "grid", grid_resolution = 30, random_candidates = 0)
    expect_equal(unname(opt$composition["A"] / total), 2/3, tolerance = 1e-8)
    expect_equal(opt$prediction, 14/3, tolerance = 1e-8)
    expect_equal(mix_table(opt, "optimum")$data$proportion, unname(opt$composition))
    expect_equal(mix_binary_decision_data(opt, "binary_optimum")$marker$.value, opt$prediction)
    expect_no_error(ggplot2::ggplot_build(mix_plot(a$fit, "binary_confidence")))
  }
})

test_that("integration: data, language, report and serialized bundle preserve estimates", {
  a <- .integration_binary_12a(); f <- a$fit
  pt <- mix_table(f, "coefficients", language = "pt", digits = 2)
  en <- mix_table(f, "coefficients", language = "en", digits = 8)
  expect_identical(pt$data, en$data)
  expect_equal(pt$data$estimate, unname(coef(f)))
  tabs <- list(coefficients = pt, anova = mix_table(f, "anova"))
  dest <- tempfile(); dir.create(dest); on.exit(unlink(dest, recursive = TRUE), add = TRUE)
  report <- mix_report(f, file = file.path(dest, "report.html"), format = "html",
    tables = tabs, auto_optimize = FALSE)
  expect_true(any(vapply(report$tables, identical, logical(1), pt)))
  bundle <- mix_export_bundle(tabs, dest, plots = list(mix_plot(f, "binary_response")))
  expect_identical(readRDS(file.path(bundle, "tables.rds")), tabs)
  expect_true(all(file.info(file.path(bundle, c("tables.html", "figure-001.pdf", "README.txt")))$size > 0))
})

test_that("integration: joint refits, conformity, decision plots and tables share candidate identity", {
  a <- .integration_binary_12a(); d <- a$runs$data; d$z <- 2*d$y + 1
  mf <- mix_multi_fit(c("y", "z"), d, a$spec, model = "scheffe_quadratic")
  op <- mix_multiopt(mf, c(y="maximize", z="maximize"),
    list(y=list(low=0,high=6),z=list(low=0,high=13)),
    constraints=list(y=c(min=3), z=c(min=7)), resolution=12, random_candidates=0)
  set.seed(42); rng <- .Random.seed
  z <- suppressWarnings(mix_conformity(op, B=30, seed=71, pareto=TRUE))
  expect_identical(.Random.seed, rng)
  expect_equal(z$diagnostics$evaluated, 30)
  expect_identical(mix_table(z, "conformity")$data, z$map)
  expect_identical(mix_table(z, "conformity_marginal")$data, z$marginal)
  expect_true(all(z$map$future_probability >= 0 & z$map$future_probability <= 1))
  p <- mix_binary_decision_data(z, "binary_conformity", quantity="future_probability")
  expect_equal(p$data$.value, z$map$future_probability[order(z$map$A)])
  expect_equal(p$info$denominator, z$diagnostics$evaluated)
  expect_equal(sum(z$bootstrap$selection$count), z$bootstrap$feasible)
  expect_no_error(ggplot2::ggplot_build(mix_plot(z, "binary_conformity")))
})

test_that("integration: process profiles and prediction tables agree at identical compositions", {
  sp <- mix_spec(c("A", "B"))
  d <- expand.grid(A=seq(0,1,by=.25), temperature=c(1,2,3), replicate=1:2)
  d$B <- 1-d$A
  d$y <- with(d, 2+8*A-6*A^2+temperature*(.5+A)) + ifelse(d$replicate==1,-.1,.1)
  f <- mix_fit("y",d,sp,model="scheffe_quadratic",process="temperature",process_order=1,mixture_process=TRUE)
  g <- mix_binary_process_data(f,resolution=11,process_levels=c(1,2,3),quantity="mean_se")
  p <- mix_predict(f,g$newdata,interval="confidence")
  expect_equal(g$grid$.prediction,p$.prediction,tolerance=1e-8)
  expect_equal(g$grid$.se,p$.se_link,tolerance=1e-8)
  slice <- mix_binary_data(f,resolution=11,process_values=c(temperature=2),interval="confidence")
  ix <- which(g$newdata$temperature==2); ix <- ix[order(g$newdata$A[ix])]
  expect_equal(g$grid$.prediction[ix],slice$grid$.prediction,tolerance=1e-8)
  expect_no_error(ggplot2::ggplot_build(mix_plot(f,"binary_process_profiles",process_levels=c(1,2,3))))
})
