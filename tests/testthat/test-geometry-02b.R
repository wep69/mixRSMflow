test_that("face lattice distinguishes all simplex and degenerate faces", {
  sp <- mix_spec(LETTERS[1:4])
  f <- mix_faces(sp)
  expect_equal(as.integer(table(f$faces$dimension)), c(4L,6L,4L,1L))
  expect_equal(f$affine_dimension, 3L)
  expect_true(all(abs(rowSums(f$centroids)-1)<1e-8))
  expect_equal(nrow(mix_faces(sp, dimensions=9)$centroids), 0L)
  expect_error(mix_faces(sp,max_faces=2), "max_faces")
  s <- mix_spec(LETTERS[1:3], lower=c(.2,0,0), upper=c(.2,1,1))
  f <- mix_faces(s)
  expect_equal(f$affine_dimension,1L)
  expect_equal(as.integer(table(f$faces$dimension)),c(2L,1L))
  p <- mix_spec(LETTERS[1:3], lower=c(.2,.3,.5), upper=c(.2,.3,.5))
  expect_equal(mix_faces(p)$affine_dimension,0L)
  expect_equal(nrow(mix_faces(p)$faces),1L)
})
test_that("Cornell section 4.12 mapping flags impossible residual allocation", {
  sp <- mix_spec(c("A","B","C"),lower=c(.1,.2,0),upper=c(.6,.8,.7))
  z <- rbind(c(.75,.125,.125),c(.125,.75,.125),c(.125,.125,.75),
             c(.5,.5,0),c(.5,0,.5),c(0,.5,.5))
  f <- mix_symmetric_transform(z,sp,c("A","B"),infeasible="report")
  expect_equal(f$diagnostics$feasible,c(TRUE,TRUE,TRUE,FALSE,TRUE,TRUE))
  expect_equal(f$diagnostics$reason[4],"undefined_residual_ratio")
  expect_equal(unname(unlist(f$data[6,])),c(.1,.6,.3),tolerance=1e-10)
  expect_equal(unname(unlist(f$data[1,])),c(.6,.3,.1),tolerance=1e-10)
  expect_error(mix_symmetric_transform(z,sp,c("A","B")),"infeasible rows")
  expect_equal(nrow(mix_symmetric_transform(z,sp,c("A","B"),infeasible="drop")$data),5L)
})
test_that("constraints are scale invariant and exact duplicates do not duplicate faces", {
  A <- rbind(c(1,1,0),c(1,1,0),c(0,0,0))
  s <- mix_spec(LETTERS[1:3],A=A,b=c(.7,.8,0))
  t <- mix_spec(LETTERS[1:3],A=A*1e-12,b=c(.7,.8,0)*1e-12)
  expect_equal(s$A,t$A,tolerance=1e-12)
  expect_equal(s$b,t$b,tolerance=1e-12)
  expect_equal(mix_faces(s)$centroids,mix_faces(t)$centroids,tolerance=1e-10)
  expect_error(mix_spec(LETTERS[1:3],A=matrix(0,1,3),b=-1),"zero-coefficient")
})
test_that("strict pseudocomponents validate bounds, names and total", {
  s <- mix_spec(LETTERS[1:3],total=100,lower=c(10,20,0),upper=c(60,80,70))
  x <- c(C=40,A=30,B=30)
  for (side in c("L","U")) {
    z <- mix_pseudocomponents(x,s,side,strict=TRUE)
    expect_equal(rowSums(z),1)
    expect_equal(unname(unlist(mix_pseudocomponents(z,s,side,TRUE,TRUE))),c(30,30,40))
  }
  expect_error(mix_pseudocomponents(c(0,20,80),s,strict=TRUE),"infeasible")
  expect_error(mix_pseudocomponents(c(1,0,0),s,inverse=TRUE,strict=TRUE),"infeasible")
  expect_error(mix_pseudocomponents(c(X=30,Y=30,Z=40),s),"names")
})
test_that("Cornell example 4.65 face counts agree with independent geometry", {
  A <- rbind(c(1,1,0,0,0,0,0),c(0,0,1,1,0,0,0),c(0,0,0,0,1,1,1))
  sp <- mix_spec(LETTERS[1:7],lower=c(.05,.1,0,0,0,.05,0),upper=c(.3,.4,.2,.25,.3,.2,.25),
    A=rbind(A,-A),b=c(.6,.4,.45,-.15,-.05,-.05))
  f <- mix_faces(sp,dimensions=0:2)
  # Printed counts are 172,567,685; independent face intersections and
  # active-normal edge rank give 172,550,683. Keep discrepancy explicit.
  expect_equal(as.integer(table(f$faces$dimension)),c(172L,550L,683L))
  expect_equal(ncol(mixRSMflow:::.mix_edge_pairs(f$vertices,sp)),550L)
})

test_that("Cornell page 188 example 4 reproduces boundary counts", {
  s <- mix_spec(LETTERS[1:8],lower=c(.50,.20,.015,.007,.002,.001,.008,.019),
    upper=c(.748,.40,.045,.021,.006,.002,.012,.025))
  f <- mix_faces(s,dimensions=0:2)
  expect_equal(as.integer(table(f$faces$dimension)),c(156L,555L,833L))
})
