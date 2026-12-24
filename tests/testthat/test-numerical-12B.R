test_that("log contrasts avoid intermediate ratio overflow and reject zero", {
  sp <- mix_spec(c("A", "B"))
  d <- data.frame(A=c(1,.2), B=c(1e-310,.8))
  z <- mix_basis(d, sp, model="logcontrast")
  expect_true(all(is.finite(z)))
  expect_equal(unname(z[,2]), log(d$A)-log(d$B), tolerance=1e-12)
  expect_error(mix_basis(d, sp, model="ratio"), "nonfinite")
  expect_error(mix_basis(data.frame(A=1,B=0),sp,model="logcontrast"),"strictly positive")
  p <- data.frame(A=.2,B=.8)
  expect_equal(unname(mix_basis(p,sp,model="logcontrast")[,2]),
    unname(mix_basis(100*p,mix_spec(c("A","B"),total=100),model="logcontrast")[,2]),tolerance=1e-12)
})

test_that("rank deficiency is rejected instead of silently aliasing coefficients", {
  sp <- mix_spec(c("A","B"))
  d <- data.frame(A=rep(.5,6),B=rep(.5,6),y=1:6)
  expect_error(mix_fit("y",d,sp,model="scheffe_linear"),"rank deficient")
  d$A <- seq(.1,.9,length.out=6);d$B <- 1-d$A
  d$y <- 2+3*d$A+c(-.1,.1,0,0,.1,-.1)
  f <- mix_fit("y",d,sp,model="scheffe_linear")
  expect_equal(unname(coef(f)),c(5,2),tolerance=1e-8)
})

test_that("zero-dimensional and narrow feasible regions retain their boundaries", {
  s <- mix_spec(c("A","B"),lower=c(.3,.7),upper=c(.3,.7))
  expect_equal(mix_faces(s)$affine_dimension,0L)
  expect_equal(unname(as.numeric(unlist(mix_vertices(s)[1,]))),c(.3,.7),tolerance=1e-9)
  for (total in c(1,100)) {
    sp <- mix_spec(c("A","B"),total=total,lower=total*c(.300001,.699997),upper=total*c(.300003,.699999))
    v <- mix_vertices(sp)
    expect_equal(sort(v$A/total),c(.300001,.300003),tolerance=1e-9)
    expect_equal(unname(rowSums(v)),rep(total,2),tolerance=1e-9)
    expect_equal(mix_faces(sp)$affine_dimension,1L)
  }
})

test_that("finite-support optimization includes the feasible boundary", {
  sp <- mix_spec(c("A","B"),lower=c(.3,.68),upper=c(.32,.7))
  a <- rep(seq(.3,.32,length.out=5),each=3)
  d <- data.frame(A=a,B=1-a,y=2+8*a-6*a^2+rep(c(-.001,0,.001),5))
  f <- mix_fit("y",d,sp,model="scheffe_quadratic")
  o <- mix_optimize(f,method="grid",grid_resolution=30,random_candidates=0)
  expect_equal(unname(o$composition["A"]),.32,tolerance=1e-8)
  expect_equal(o$prediction,2+8*.32-6*.32^2,tolerance=1e-8)
})
