# Cornell (2002), 3rd ed., Table 2.4, p. 38; Table 2.7, p. 45.
# Numerical facts transcribed for verification, not a reproduction of the book.
test_that("Cornell yarn example reproduces quadratic coefficients and inference", {
  sp <- mix_spec(c("A", "B", "C"))
  pts <- rbind(c(1,0,0), c(.5,.5,0), c(0,1,0), c(0,.5,.5), c(0,0,1), c(.5,0,.5))
  yy <- list(c(11,12.4), c(15,14.8,16.1), c(8.8,10), c(10,9.7,11.8), c(16.8,16), c(17.7,16.4,16.6))
  d <- as.data.frame(pts[rep(seq_len(6), lengths(yy)), , drop=FALSE])
  names(d) <- sp$components; d$y <- unlist(yy)
  fit <- mix_fit("y", d, sp, model="scheffe_quadratic")
  expect_equal(unname(coef(fit)), c(11.7,9.4,16.4,19,11.4,-9.6), tolerance=1e-9)
  a <- mix_anova(fit)
  expect_equal(a$df, c(5,9,0,9,14))
  expect_equal(a$SS, c(128.296,6.56,0,6.56,134.856), tolerance=1e-9)
  expect_equal(a$F[1], 35.2031707317073, tolerance=1e-9)
  expect_equal(a$p_value[1], 1.20238253760416e-5, tolerance=1e-9)
  expect_equal(unname(sqrt(diag(fit$vcov))), rep(c(.603692342542494,2.608249022),each=3), tolerance=1e-7)
  ctab <- mix_compare(fit)
  expect_equal(ctab$R2, .9513555199620336, tolerance=1e-9)
  expect_equal(ctab$R2_adjusted, .92433080882983, tolerance=1e-9)
  expect_equal(ctab$PRESS, 18.295, tolerance=1e-9)
  H <- mix_diagnose(fit,hat_matrix=TRUE)$hat_matrix
  expect_equal(sum(diag(H)), 6, tolerance=1e-9)
  expect_equal(unname(diag(H)), 1/rep(lengths(yy),lengths(yy)), tolerance=1e-9)
  pr <- mix_predict(fit,data.frame(A=2/3,B=1/3,C=0),interval="confidence")
  expect_equal(pr$.prediction,15.1555555555556,tolerance=1e-9)
  expect_equal(pr$.se_link,.463106150696561,tolerance=1e-9)
  expect_equal(c(pr$.lower,pr$.upper),c(14.10793666,16.20317445),tolerance=1e-7)
  slack <- mix_reparameterize(fit,slack_component="C")
  expect_equal(mix_predict(fit)$.prediction,mix_predict(slack)$.prediction,tolerance=1e-9)
})

test_that("Cornell Tables 2.1 and 2.2: design and canonical basis dimensions", {
  for (q in 3:6) {
    sp <- mix_spec(paste0("x",seq_len(q)))
    for (m in 1:4) {
      d <- mix_design(sp,"simplex_lattice",degree=m)$data
      expect_equal(nrow(d),choose(q+m-1,m))
      expect_equal(rowSums(d[,sp$components]),rep(1,nrow(d)),tolerance=1e-10)
      expect_true(all(as.matrix(d[,sp$components]) >= 0))
    }
    d <- mix_design(sp,"simplex_lattice",degree=3)$data
    models <- c("scheffe_linear","scheffe_quadratic","scheffe_special_cubic","scheffe_cubic")
    sizes <- c(q, q+choose(q,2), q+choose(q,2)+choose(q,3), choose(q+2,3))
    for (i in seq_along(models)) {
      X <- mix_basis(d,sp,model=models[i])
      expect_equal(ncol(X),sizes[i]); expect_equal(qr(X)$rank,sizes[i])
    }
    sc <- mix_design(sp,"simplex_centroid")$data
    expect_equal(nrow(sc),2^q-1)
  }
})

test_that("Cornell Section 4.2: lower-bound simplex transformation", {
  sp <- mix_spec(c("A","B","C"),lower=c(.35,.20,.15))
  z <- diag(3); colnames(z) <- sp$components
  xx <- mix_pseudocomponents(z,sp,type="L",inverse=TRUE)
  expect_equal(unname(as.matrix(xx)),rbind(c(.65,.20,.15),c(.35,.50,.15),c(.35,.20,.45)),tolerance=1e-9)
  expect_equal(unname(as.matrix(mix_pseudocomponents(xx,sp,type="L"))),unname(z),tolerance=1e-9)
})
