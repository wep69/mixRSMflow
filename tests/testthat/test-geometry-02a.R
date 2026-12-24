test_that("Cornell lattice and centroid sizes are preserved", {
  for (q in 3:6) {
    sp <- mix_spec(LETTERS[seq_len(q)])
    for (m in 1:4) {
      d <- mix_design(sp, "simplex_lattice", degree = m)
      expect_equal(nrow(d$data), choose(q+m-1,q-1))
      expect_equal(rowSums(d$data[sp$components]), rep(1,nrow(d$data)))
    }
    expect_equal(nrow(mix_design(sp,"simplex_centroid")$data), 2^q-1)
  }
  expect_equal(nrow(mix_design(mix_spec(LETTERS[1:3]), "augmented_centroid")$data), 10L)
})

test_that("classical designs map onto exact L and U simplices", {
  for (side in c("L", "U")) {
    sp <- if (side == "L") mix_spec(LETTERS[1:3], lower=c(.1,.2,.3)) else
      mix_spec(LETTERS[1:3], upper=c(.4,.4,.4))
    d <- mix_design(sp,"simplex_lattice",degree=2)
    expect_equal(d$metadata$geometry,paste0(side,"_simplex"))
    expect_equal(nrow(d$data),6L)
    Z <- mix_pseudocomponents(d$data[sp$components],sp,side)
    expect_equal(rowSums(Z),rep(1,6))
    expect_true(all(abs(as.matrix(Z)*2-round(as.matrix(Z)*2))<1e-8))
  }
  sp <- mix_spec(LETTERS[1:3], lower=.1, upper=.6)
  d <- mix_design(sp,"simplex_lattice",degree=7)
  expect_equal(d$metadata$geometry,"filtered_L_candidates")
  expect_true(all(as.matrix(d$data[sp$components])<=.6+1e-8))
  expect_error(mix_design(sp,"simplex_lattice",degree=1.2),"positive integer")
})

test_that("Cornell Table 4.10 has 12 vertices and 18 true edges", {
  sp <- mix_spec(c("P","E","F","C"),lower=c(.8,.3,.1,.2)/2.4,
                 upper=c(1.6,.7,.5,.6)/2.4)
  V <- mix_vertices(sp)
  expect_equal(nrow(V),12L)
  d <- mix_design(sp,"extreme_vertices",include_centroid=FALSE)
  expect_equal(d$metadata$edge_count,18L)
  expect_equal(nrow(d$data),30L)
  expect_true(all(abs(rowSums(d$data[sp$components])-1)<1e-8))
})

test_that("affine hull handles equality restrictions and singleton regions", {
  sp <- mix_spec(LETTERS[1:3],lower=c(.2,0,0),upper=c(.2,1,1))
  d <- mix_design(sp,"symmetric_simplex")
  expect_equal(d$metadata$affine_dimension,1L)
  expect_equal(nrow(d$data),3L)
  expect_equal(d$data$A,rep(.2,3))
  expect_equal(mix_design(sp,"extreme_vertices")$metadata$edge_count,1L)
  sp0 <- mix_spec(LETTERS[1:3],lower=c(.2,.3,.5))
  expect_equal(nrow(mix_design(sp0,"simplex_lattice")$data),1L)
  expect_equal(nrow(mix_design(sp0,"symmetric_simplex")$data),1L)
})

test_that("symmetric simplex is a feasible full quadratic candidate design", {
  sp <- mix_spec(LETTERS[1:3], A=matrix(c(1,1,0),1),b=.65,
                 lower=c(.05,.05,.05))
  d <- mix_design(sp,"symmetric_simplex",include_centroid=FALSE)
  expect_equal(nrow(d$data),6L)
  expect_true(all(d$data$A+d$data$B<=.65+1e-8))
  expect_equal(qr(mix_basis(d$data,sp,model="scheffe_quadratic"))$rank,6L)
})

test_that("Cornell Table 4.11 A and B recover eight vertices and twelve edges", {
  for (restricted in c(FALSE,TRUE)) {
    sp <- mix_spec(LETTERS[1:4], lower=c(.2,.1,.1,.15), upper=c(1,1,.2,.35),
                   A=if (restricted) rbind(c(0,0,1,1),c(0,0,1,1)) else NULL,
                   b=if (restricted) c(.25,.45) else NULL,
                   dir=if (restricted) c(">=","<=") else "<=")
    expect_equal(nrow(mix_vertices(sp)),8L)
    d <- mix_design(sp,"extreme_vertices",include_centroid=FALSE)
    expect_equal(d$metadata$edge_count,12L)
    expect_equal(nrow(d$data),20L)
  }
})
