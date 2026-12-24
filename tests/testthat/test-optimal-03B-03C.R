test_that("exact enumeration reaches independently computed finite-support optima", {
  sp <- mix_spec(c("A","B","C"))
  ca <- data.frame(A=c(1,0,0,.5,.5,0), B=c(0,1,0,.5,0,.5), C=c(0,0,1,0,.5,.5))
  for (replicate in c(FALSE,TRUE)) {
    for (cr in c("D","A","I","G","E")) {
      d <- mix_optimal_design(sp,"scheffe_linear",runs=4,criterion=cr,algorithm="exact",candidates=ca,evaluation=ca,allow_replicates=replicate)
      expect_true(d$metadata$global_discrete_certificate)
      expect_equal(d$metadata$search_diagnostics[[1]]$evaluations,if(replicate) 126L else 15L)
      v <- mix_design_eval(d,model="scheffe_linear",evaluation=ca)
      # Direct independent R enumeration, normalized criteria and common support.
      cmb <- if(replicate) combn(9,4) else combn(6,4)
      vals <- apply(cmb,2,function(j) {
        if(replicate) j <- j-seq_along(j)+1L
        X <- as.matrix(ca[j,]); M <- crossprod(X)/4
        if(qr(M)$rank<3) return(NA_real_)
        inv <- solve(M); pv <- rowSums((as.matrix(ca)%*%inv)*as.matrix(ca))
        switch(cr,D=det(M)^(1/3),A=sum(diag(inv)),I=mean(pv),G=max(pv),E=min(eigen(M,symmetric=TRUE,only.values=TRUE)$values))
      })
      expected <- if(cr %in% c("D","E")) max(vals,na.rm=TRUE) else min(vals,na.rm=TRUE)
      expect_equal(unname(v$measures[cr]),expected,tolerance=1e-8)
    }
  }
  for (alg in c("fedorov","coordinate","ga","hybrid","exchange")) {
    d <- mix_optimal_design(sp,"scheffe_linear",runs=4,algorithm=alg,candidates=ca,starts=1,max_iter=3,population=5,generations=2,seed=3)
    expect_equal(nrow(d$data),4L); expect_true(mix_estimability(d,model="scheffe_linear")$full_rank)
    tr <- d$metadata$search_diagnostics[[1]]$trace
    expect_true(all(diff(tr)<=1e-9)); expect_false(d$metadata$global_discrete_certificate)
  }
  expect_error(mix_optimal_design(sp,"scheffe_linear",runs=4,algorithm="exact",candidates=ca,exact_limit=10),"budget")
  expect_error(mix_optimal_design(sp,"scheffe_quadratic",runs=3,candidates=ca),"estimate")
  set.seed(42); old <- .Random.seed
  invisible(mix_optimal_design(sp,"scheffe_linear",runs=4,algorithm="fedorov",candidates=ca,starts=1,max_iter=2))
  expect_identical(.Random.seed,old)
})

test_that("weighted integration is consistent and rank-first augmentation works", {
  sp <- mix_spec(c("A","B","C")); ca <- mix_design(sp,"simplex_lattice",degree=2)$data[sp$components]
  w <- seq_len(nrow(ca)); d <- mix_optimal_design(sp,"scheffe_linear",runs=4,criterion="I",algorithm="exact",candidates=ca,evaluation=ca,evaluation_weights=w)
  ev <- mix_design_eval(d,model="scheffe_linear",evaluation=ca,evaluation_weights=w)
  expect_equal(unname(ev$measures["I"]),sum(w*ev$scaled_prediction_variance)/sum(w))
  expect_equal(unname(ev$measures["I"]),4*d$metadata$objective,tolerance=1e-8)
  expect_equal(tail(ev$fds$fraction,1),1); expect_true(all(ev$vif_uncentered>=1-1e-8))
  d0 <- mix_design(sp,"simplex_lattice",degree=1)
  a <- mix_augment(d0,3,model="scheffe_quadratic",resolution=3,candidates=0)
  expect_equal(a$metadata$rank_trace,3:6); expect_true(a$metadata$full_rank)
})
