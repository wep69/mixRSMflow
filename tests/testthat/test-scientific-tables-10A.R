.table_fixture_10a <- function() {
  sp <- mix_spec(c("A","B","C"))
  pts <- rbind(c(1,0,0), c(.5,.5,0), c(0,1,0), c(0,.5,.5), c(0,0,1), c(.5,0,.5))
  yy <- list(c(11,12.4), c(15,14.8,16.1), c(8.8,10), c(10,9.7,11.8), c(16.8,16), c(17.7,16.4,16.6))
  d <- as.data.frame(pts[rep(seq_len(6), lengths(yy)), , drop=FALSE]); names(d) <- sp$components
  d$y <- unlist(yy)
  list(d=d,sp=sp,f=mix_fit("y",d,sp),linear=mix_fit("y",d,sp,"scheffe_linear"))
}
test_that("raw ANOVA and coefficient inference are invariant to display settings", {
  a <- .table_fixture_10a(); f <- a$f
  en <- mix_table(f,"anova",digits=2,p_digits=3); pt <- mix_table(f,"anova",language="pt",digits=6,p_digits=5)
  expect_identical(en$data,mix_anova(f)); expect_identical(pt$data,en$data)
  expect_equal(en$data$SS,c(128.296,6.56,0,6.56,134.856),tolerance=1e-8)
  expect_identical(en$display$p_value[1],"< 0.001")
  expect_identical(pt$display[["Valor p"]][1],"0,00001")
  expect_equal(en$data$df,c(5,9,0,9,14))
  expect_identical(en$metadata$total_type,"centered")
  expect_true(is.na(en$data$p_value[3])); expect_identical(en$display$p_value[3],"NA")
  ctab <- mix_table(f,level=.95,units=c(estimate="N"))
  expect_equal(ctab$data$estimate,unname(coef(f)),tolerance=1e-12)
  expect_equal(ctab$data$std_error,unname(sqrt(diag(vcov(f)))),tolerance=1e-12)
  expect_equal(ctab$data$conf_low,unname(coef(f)-qt(.975,9)*sqrt(diag(vcov(f)))),tolerance=1e-12)
  expect_true("estimate (N)" %in% names(ctab$display)); expect_true(is.numeric(ctab$data$estimate))
  expect_identical(ctab$metadata$interval_method,"pointwise_t")
  expect_error(mix_table(f,digits=1.5),"precision")
  expect_error(mix_table(f,units=c(bad="N")),"units")
})
test_that("design and diagnostic tables preserve order and comparison identifiers", {
  a <- .table_fixture_10a(); d <- mix_design(a$sp,"simplex_lattice",degree=2,randomize=FALSE)
  expect_identical(mix_table(d)$data,d$data)
  s <- mix_table(d,"design_summary")$data
  expect_equal(s$value[s$metric=="runs"],nrow(d$data))
  ev <- mix_design_eval(d,evaluation=d$data)
  q <- mix_table(ev)$data
  expect_equal(q$value,as.numeric(ev$measures)); expect_true(is.na(q$unscaled[q$metric=="condition"]))
  dg <- mix_diagnose(a$f)
  expect_identical(mix_table(dg)$data,dg$observations)
  expect_identical(mix_table(a$f,"diagnostics")$data,dg$observations)
  cc <- mix_table(list(linear=a$linear,quadratic=a$f),criterion="PRESS")$data
  expect_identical(cc$label,c("linear","quadratic")[cc$id])
  expect_equal(cc$PRESS,mix_compare(a$linear,a$f,criterion="PRESS")$PRESS)
  expect_error(mix_table(d,"anova"),"classical")
  weird <- mix_design(mix_spec(c("p_value","df")),"simplex_lattice",degree=2,randomize=FALSE)
  w <- mix_table(weird,digits=3)
  expect_true(any(w$display$df=="0.500")); expect_true(any(w$display$p_value=="0.000"))
})
test_that("GLM table labels deviance and link-scale Wald intervals", {
  sp <- mix_spec(c("A","B")); d <- data.frame(A=seq(0,1,length.out=8),y=c(2,3,4,3,6,7,7,9)); d$B <- 1-d$A
  f <- mix_fit("y",d,sp,"scheffe_linear",family=stats::poisson())
  a <- mix_table(f,"anova"); expect_identical(names(a$data),c("source","df","deviance")); expect_equal(a$data$deviance,f$fit$deviance)
  c <- mix_table(f); expect_true(all(is.na(c$data$df))); expect_equal(c$data$conf_high,unname(coef(f)+qnorm(.975)*sqrt(diag(vcov(f)))))
  expect_identical(c$metadata$interval_method,"pointwise_wald_normal")
})
