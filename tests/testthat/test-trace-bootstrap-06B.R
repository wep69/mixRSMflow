test_that("shared trace draws preserve exact reference contrasts and offsets", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_demo_data("mixture",n_rep=3,seed=42)
  d$off <- seq_len(nrow(d))/10; d$response <- d$response+d$off
  f <- mix_fit("response",d,sp,offset="off")
  b <- mix_trace_bootstrap(f,n=9,B=100,seed=23,method="parametric",offset_value=4)
  t <- b$table; e <- t[t$.trace_estimand=="effect",]; m <- t[t$.trace_estimand=="mean",]
  expect_equal(b$successful,100L)
  expect_equal(unname(b$band_status),c("ok","ok"))
  ref <- e$.delta==0
  expect_true(all(e$.trace_estimate[ref]==0 & e$.trace_se[ref]==0))
  expect_true(all(e$.trace_sim_lower[ref]==0 & e$.trace_sim_upper[ref]==0))
  expect_equal(m$.trace_estimate,mix_predict(f,m,new_offset=rep(4,nrow(m)))$.prediction,tolerance=1e-9)
  expect_equal(m$.trace_estimate[ref],rep(m$.trace_estimate[ref][1],sum(ref)))
  expect_equal(e$.trace_estimate,m$.trace_estimate-m$.trace_estimate[which(ref)[1]],tolerance=1e-9)
  expect_true(all(m$.trace_sim_lower<=m$.trace_estimate & m$.trace_sim_upper>=m$.trace_estimate))
  X <- mixRSMflow:::.mix_new_basis(f,m)
  pred <- b$bootstrap$draws%*%t(X)+4
  z <- sweep(sweep(pred,2,m$.trace_estimate,"-"),2,m$.trace_se,"/")
  expect_equal(unname(b$critical["mean"]),as.numeric(quantile(apply(abs(z),1,max),.95,type=1)))
})

test_that("trace bootstrap is reproducible and supports restricted Piepel paths", {
  sp <- mix_spec(c("A","B","C"),lower=c(.1,.2,.1),upper=c(.7,.7,.7))
  dd <- mix_design(sp,"simplex_lattice",degree=6)$data
  d <- dd[rep(seq_len(nrow(dd)),each=3),]
  set.seed(2); d$y <- with(d,A+2*B+4*C+3*A*B+rnorm(nrow(d),sd=.1))
  f <- mix_fit("y",d,sp)
  old <- .Random.seed
  a <- mix_trace_bootstrap(f,components=c("A","B"),type="piepel",n=9,B=100,seed=10)
  expect_identical(.Random.seed,old)
  b <- mix_trace_bootstrap(f,components=c("A","B"),type="piepel",n=9,B=100,seed=10)
  expect_identical(a$table,b$table)
  expect_equal(rowSums(a$table[c("A","B","C")]),rep(1,nrow(a$table)),tolerance=1e-8)
  expect_true(all(a$table$A>=.1-1e-8 & a$table$B>=.2-1e-8 & a$table$C>=.1-1e-8))
  expect_s3_class(mix_plot(a,estimand="effect",band="simultaneous"),"ggplot")
  expect_error(mix_trace_bootstrap(f,B=100,method="parametric",interval="bca"),"BCa")
  expect_error(mix_trace_bootstrap(f,B=10),"B must")
  expect_error(mix_trace_bootstrap(f,components=c("A","A")),"unique")
})

test_that("pointwise BCa handles fixed contrasts and undefined jackknife", {
  fn <- mixRSMflow:::.mix_trace_intervals
  set.seed(21); dr <- cbind(rnorm(1000),rep(0,1000))
  j <- cbind(seq(-.1,.1,length.out=20),rep(0,20))
  u <- fn(dr,c(0,0),c(FALSE,TRUE),.95,"bca",j,TRUE)
  expect_true(all(is.finite(u$ci)))
  expect_equal(unname(u$ci[2,]),c(0,0))
  j[1,1] <- NA_real_
  u <- fn(dr,c(0,0),c(FALSE,TRUE),.95,"bca",j,TRUE)
  expect_true(all(is.na(u$ci[1,])))
  expect_equal(u$band_status,"ok")
  u <- fn(dr,c(0,0),c(FALSE,FALSE),.95,"percentile",NULL,TRUE)
  expect_equal(u$band_status,"zero_or_invalid_bootstrap_sd")
  expect_true(all(is.na(u$band)))
  u <- fn(dr,c(0,0),c(FALSE,TRUE),.95,"percentile",NULL,FALSE)
  expect_true(all(is.na(u$ci)))
  expect_equal(u$band_status,"insufficient_refits")
})

test_that("pairs BCa uses the active model basis and shared contrasts", {
  sp <- mix_spec(c("A","B","C"))
  d <- mix_demo_data("mixture",n_rep=5,seed=24)
  f <- mix_fit("response",d,sp,model="scheffe_quadratic",terms=c("A","B","C"))
  b <- mix_trace_bootstrap(f,components="A",n=7,B=300,method="pairs",interval="bca",seed=32)
  expect_equal(ncol(b$bootstrap$draws),3L)
  e <- b$table[b$table$.trace_estimand=="effect" & b$table$.delta==0,]
  expect_equal(e$.trace_lower,0)
  expect_equal(e$.trace_upper,0)
  expect_true(all(b$table$.trace_status %in% c("ok","BCa undefined or insufficient tail resolution")))
})
