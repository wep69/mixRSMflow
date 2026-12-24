# Internal design geometry. All constraints are in original mixture units.
.mix_classical_map <- function(Z, spec) {
  q <- spec$q
  L <- spec$total - sum(spec$lower)
  U <- sum(spec$upper) - spec$total
  mapped <- function(W, side) {
    if (side == "L") sweep(W * L, 2L, spec$lower, "+")
    else sweep(-W * U, 2L, spec$upper, "+")
  }
  df <- function(W) stats::setNames(as.data.frame(W), spec$components)
  feasible <- function(W) all(apply(W, 1L, .mix_feasible, spec = spec))
  if (L <= spec$tol || U <= spec$tol) {
    X <- df(matrix(if (L <= spec$tol) spec$lower else spec$upper, 1L))
    return(list(data = .mix_filter_feasible(X, spec), geometry = "singleton"))
  }
  if (feasible(mapped(diag(q), "L"))) {
    side <- "L"; geometry <- "L_simplex"
  } else if (feasible(mapped(diag(q), "U"))) {
    side <- "U"; geometry <- "U_simplex"
  } else {
    side <- "L"; geometry <- "filtered_L_candidates"
  }
  X <- .mix_filter_feasible(df(mapped(Z, side)), spec)
  list(data = .mix_unique_rows(X), geometry = geometry)
}

# A pair is an edge iff the common active face has dimension one.
.mix_edge_pairs <- function(V, spec) {
  n <- nrow(V); q <- spec$q
  if (n < 2L) return(matrix(integer(), 2L, 0L))
  A <- rbind(diag(q), -diag(q), spec$A)
  b <- c(spec$upper, -spec$lower, spec$b)
  scale <- sqrt(rowSums(A^2)); scale[scale == 0] <- 1
  A <- A / scale; b <- b / scale
  active <- abs(sweep(A %*% t(as.matrix(V)), 1L, b, "-")) <= spec$tol
  if (choose(n, 2) > 1000000) .mix_stop("Too many vertex pairs to enumerate edges safely.")
  pairs <- utils::combn(n, 2L)
  keep <- vapply(seq_len(ncol(pairs)), function(j) {
    ids <- pairs[, j]
    common <- active[, ids[1L]] & active[, ids[2L]]
    qr(rbind(rep(1, q), A[common, , drop = FALSE]), tol = spec$tol)$rank == q - 1L
  }, logical(1))
  pairs[, keep, drop = FALSE]
}

# A regular inscribed simplex in the affine hull, followed by its degree-2
# lattice. This is not Cornell's componentwise transformation (section 4.12).
.mix_inscribed_simplex <- function(spec, include_centroid) {
  V <- mix_vertices(spec)
  if (!nrow(V)) .mix_stop("No feasible vertices found.")
  center <- colMeans(V)
  W <- sweep(as.matrix(V), 2L, center, "-")
  sv <- svd(W, nu = 0L)
  d <- sum(sv$d > spec$tol * max(1, max(sv$d)))
  if (!d) return(list(data = V[1L, , drop = FALSE], dimension = 0L))
  directions <- .mix_orthonormal_basis(d + 1L) %*% t(sv$v[, seq_len(d), drop = FALSE])
  A <- rbind(diag(spec$q), -diag(spec$q), spec$A)
  b <- c(spec$upper, -spec$lower, spec$b)
  norm <- sqrt(rowSums(A^2)); norm[norm == 0] <- 1
  A <- A / norm; b <- b / norm
  slack <- b - drop(A %*% center)
  rates <- A %*% t(directions)
  limits <- matrix(rep(pmax(slack, 0), d + 1L), nrow(A))
  mask <- rates > spec$tol
  radius <- min(limits[mask] / rates[mask])
  if (!is.finite(radius) || radius <= spec$tol) .mix_stop("Inscribed simplex is numerically degenerate.")
  vertices <- sweep(0.8 * radius * directions, 2L, center, "+")
  X <- .mix_simplex_grid(d + 1L, 2L) %*% vertices
  if (include_centroid) X <- rbind(X, center)
  X <- stats::setNames(as.data.frame(X), spec$components)
  if (!all(apply(X, 1L, .mix_feasible, spec = spec))) .mix_stop("Inscribed simplex violates a constraint within numerical tolerance.")
  list(data = .mix_unique_rows(X), dimension = d)
}
