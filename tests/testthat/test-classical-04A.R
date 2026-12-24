test_that("canonical bases reproduce degree counts and full ranks", {
  for(q in 2:5) {
    sp <- mix_spec(LETTERS[seq_len(q)]); d <- mix_design(sp,"simplex_lattice",degree=4)$data
    models <- c("scheffe_linear","scheffe_quadratic","scheffe_special_cubic","scheffe_cubic","scheffe_special_quartic","scheffe_quartic")
    counts <- c(q,choose(q+1,2),q+choose(q,2)+choose(q,3),choose(q+2,3),q+choose(q,2)+3*choose(q,3),choose(q+3,4))
    for(i in seq_along(models)) {
      X <- mix_basis(d,sp,models[i]); expect_equal(ncol(X),counts[i]); expect_equal(qr(X)$rank,counts[i])
    }
  }
})
test_that("Cornell quadratic contrasts and slack predictions agree", {
  sp <- mix_spec(c("A","B","C")); ca <- data.frame(A=c(1,0,0,.5,.5,0),B=c(0,1,0,.5,0,.5),C=c(0,0,1,0,.5,.5),y=c(5,7,9,8,9,10))
  d <- rbind(ca,ca); d$y[7:12] <- d$y[7:12]+.2
  fit <- mix_fit("y",d,sp); expect_equal(unname(coef(fit)),c(5.1,7.1,9.1,8,8,8),tolerance=1e-9)
  for(slack in sp$components) expect_equal(fitted(mix_reparameterize(fit,slack)),fitted(fit),tolerance=1e-8)
  reduced <- mix_fit("y",d,sp,terms=c("A","B","C","A:B"))
  expect_error(mix_reparameterize(reduced),"full canonical")
  expect_error(mix_fit("y",d,sp,terms=1.5),"integer")
  expect_error(mix_basis(d[FALSE,],sp),"rows")
  expect_error(mix_basis(d,sp,process="A"),"distinct")
})
