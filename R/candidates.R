.mix_count <- function(x, name, minimum = 0L, maximum = 1000000L) {
  if (length(x) != 1L || !is.numeric(x) || !is.finite(x) ||
      x != floor(x) || x < minimum || x > maximum)
    .mix_stop(name, " must be an integer in [", minimum, ", ", maximum, "].")
  as.integer(x)
}

#' Generate feasible candidates in a mixture polytope
#'
#' Includes vertices, center-to-vertex segments and a mapped classical lattice.
#' Optional face centers are vertex averages. Random candidates use hit-and-run
#' in the affine hull, starting at the vertex average. The draws are correlated
#' and approximate uniformity after burn-in; the combined candidate set is not
#' a uniform integration sample. No projection of infeasible points is used.
#' @param spec Polytope mixture specification.
#' @param resolution Positive integer number of subdivisions.
#' @param random_n Number of hit-and-run draws.
#' @param face_dimensions Optional dimensions of faces whose vertex averages are included.
#' @param burnin Number of initial transitions discarded.
#' @param thin Number of transitions between saved draws.
#' @param seed Random seed; caller RNG state is restored.
#' @param max_candidates Allocation limit for the combined candidate set before deduplication.
#' @return Data frame of unique feasible compositions, with candidate metadata.
#' @export
mix_candidates <- function(spec, resolution = 12L, random_n = 0L,
                           face_dimensions = NULL, burnin = 100L, thin = 5L,
                           seed = 1L, max_candidates = 1000000L) {
  stopifnot(inherits(spec, "mix_spec"))
  if (!identical((spec$region %||% list(type = "polytope"))$type, "polytope"))
    .mix_stop("mix_candidates requires a polytope region.")
  resolution <- .mix_count(resolution, "resolution", 1L)
  random_n <- .mix_count(random_n, "random_n")
  burnin <- .mix_count(burnin, "burnin")
  thin <- .mix_count(thin, "thin", 1L)
  max_candidates <- .mix_count(max_candidates, "max_candidates", 1L)
  if (as.double(random_n) * thin + burnin > 10000000)
    .mix_stop("Requested hit-and-run chain exceeds ten million transitions.")
  f <- if (!is.null(face_dimensions)) mix_faces(spec, dimensions = face_dimensions) else NULL
  V <- if (is.null(f)) mix_vertices(spec) else f$vertices
  if (!nrow(V)) .mix_stop("No feasible vertices found.")
  W <- as.matrix(V); q <- spec$q; center <- colMeans(W)
  sv <- svd(sweep(W, 2L, center, "-"), nu = 0L)
  d <- sum(sv$d > spec$tol * max(1, max(sv$d)))
  if (d == 0L) {
    out <- V[1L, , drop = FALSE]
    attr(out, "candidate_metadata") <- list(affine_dimension = 0L, random_requested = random_n,
      random_generated = 0L, random_method = "singleton", uniform_integration = FALSE)
    return(out)
  }
  count <- choose(q + resolution - 1, q - 1)
  cap <- 1 + nrow(W) * as.double(resolution) + random_n +
    (if (is.null(f)) 0 else nrow(f$centroids))
  if (cap > max_candidates) .mix_stop("Candidate allocation exceeds max_candidates.")
  # A full lattice is optional when it would exhaust the allocation budget.
  lattice <- if (is.finite(count) && count + cap <= max_candidates)
    .mix_classical_map(.mix_simplex_grid(q, resolution), spec)$data else V[FALSE, , drop = FALSE]
  rays <- do.call(rbind, lapply(seq_len(resolution)/resolution, function(t)
    sweep(W * t, 2L, center * (1-t), "+")))
  R <- matrix(numeric(), 0L, q)
  if (random_n > 0L) {
    had_seed <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
    if (had_seed) old_seed <- get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
    on.exit(if (had_seed) assign(".Random.seed", old_seed, envir = .GlobalEnv) else
      if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) rm(".Random.seed", envir = .GlobalEnv), add = TRUE)
    set.seed(seed)
    Q <- sv$v[, seq_len(d), drop = FALSE]
    A <- rbind(diag(q), -diag(q), spec$A); b <- c(spec$upper, -spec$lower, spec$b)
    x <- center; R <- matrix(NA_real_, random_n, q); k <- 0L
    for (it in seq_len(burnin + random_n * thin)) {
      z <- stats::rnorm(d); u <- drop(Q %*% (z/sqrt(sum(z^2))))
      slope <- drop(A %*% u); slack <- b - drop(A %*% x)
      pos <- slope > 1e-12; neg <- slope < -1e-12
      lo <- max(slack[neg]/slope[neg]); hi <- min(slack[pos]/slope[pos])
      if (!is.finite(lo) || !is.finite(hi) || lo > hi + spec$tol)
        .mix_stop("Could not compute a feasible chord in the affine hull.")
      if (hi > lo) {
        trial <- x + stats::runif(1L, lo, hi) * u
        if (!.mix_feasible(trial, spec)) .mix_stop("Hit-and-run generated an infeasible point.")
        x <- trial
      }
      if (it > burnin && (it-burnin) %% thin == 0L) { k <- k+1L; R[k, ] <- x }
    }
  }
  X <- rbind(center, rays, as.matrix(lattice), if (is.null(f)) NULL else as.matrix(f$centroids), R)
  out <- stats::setNames(as.data.frame(X, check.names = FALSE), spec$components)
  if (nrow(.mix_filter_feasible(out, spec)) != nrow(out)) .mix_stop("Candidate set contains infeasible rows.")
  out <- .mix_unique_rows(out); rownames(out) <- NULL
  attr(out, "candidate_metadata") <- list(affine_dimension = d, random_requested = random_n,
    random_generated = nrow(R), random_method = "hit_and_run_affine", uniform_integration = FALSE,
    lattice_included = nrow(lattice) > 0L, burnin = burnin, thin = thin, seed = seed)
  out
}

#' Assess estimability before conducting a mixture experiment
#' @param design Mixture design or data frame.
#' @param spec Mixture specification for data-frame input.
#' @param model Model basis name.
#' @param process Numeric process variable names.
#' @param process_order Process polynomial order.
#' @param mixture_process Include mixture-process interaction terms.
#' @param tol Relative numerical rank threshold on column-scaled singular values.
#' @return Rank, coefficient estimability flag, degrees of freedom and singular values.
#' @export
mix_estimability <- function(design, spec = NULL, model = "scheffe_quadratic",
                             process = NULL, process_order = 2L, mixture_process = FALSE,
                             tol = 1e-9) {
  if (inherits(design, "mix_design")) { spec <- spec %||% design$spec; design <- design$data }
  if (!inherits(spec, "mix_spec")) .mix_stop("A mixture specification is required.")
  dat <- as.data.frame(design, check.names = FALSE)
  if (!nrow(dat) || nrow(.mix_filter_feasible(dat, spec)) != nrow(dat))
    .mix_stop("Design must contain feasible runs.")
  if (length(tol) != 1L || !is.numeric(tol) || !is.finite(tol) || tol <= 0 || tol >= 1)
    .mix_stop("tol must lie in (0,1).")
  X <- mix_basis(dat, spec, model, process = process, process_order = process_order,
                 mixture_process = mixture_process)
  scales <- sqrt(colSums(X^2)); scales[scales == 0] <- 1
  s <- svd(sweep(X, 2L, scales, "/"), nu = 0L, nv = 0L)$d
  rank <- sum(s > max(s) * tol); p <- ncol(X); n <- nrow(X)
  list(rank = rank, p = p, n = n, full_rank = rank == p,
       residual_df = n-rank, condition_scaled = if (rank == p) max(s)/min(s) else Inf,
       singular_values = s, tol = tol)
}

#' Add independently replicated runs and check compositions
#'
#' Only unblocked pure-mixture designs are supported. Repetition denotes new
#' experimental units, not repeated measurement of the same unit. Check points
#' are tagged for explicit validation or lack-of-fit workflows, not removed
#' automatically by mix_fit.
#' @param design Unblocked pure-mixture design.
#' @param replicates Number of independent runs per original design row.
#' @param check_points Optional data frame of new feasible compositions.
#' @param check_replicates Number of runs per check composition.
#' @param randomize Randomize all run positions.
#' @param seed Randomization seed.
#' @return Mixture design with run, point, replicate and role identifiers.
#' @export
mix_design_runs <- function(design, replicates = 1L, check_points = NULL,
                            check_replicates = 1L, randomize = TRUE, seed = 1L) {
  if (!inherits(design, "mix_design")) .mix_stop("design must be a mix_design.")
  spec <- design$spec; comps <- spec$components
  if (!all(names(design$data) %in% c(comps, ".run")))
    .mix_stop("Only unblocked pure-mixture designs without extra columns are supported.")
  replicates <- .mix_count(replicates, "replicates", 1L)
  check_replicates <- .mix_count(check_replicates, "check_replicates", 1L)
  D <- design$data[comps]; C <- D[FALSE, , drop = FALSE]
  if (!is.null(check_points)) {
    C <- stats::setNames(as.data.frame(.mix_geometry_matrix(check_points, spec)), comps)
    if (nrow(.mix_filter_feasible(C, spec)) != nrow(C)) .mix_stop("Check points must be feasible.")
  }
  if (!nrow(D) || nrow(.mix_filter_feasible(D, spec)) != nrow(D)) .mix_stop("Design must be feasible.")
  if (nrow(.mix_unique_rows(rbind(D,C))) != nrow(D)+nrow(C))
    .mix_stop("Original and check compositions must be distinct; use replication arguments for repeated runs.")
  if (nrow(D)*as.double(replicates) + nrow(C)*as.double(check_replicates) > 1000000)
    .mix_stop("Requested design exceeds one million runs.")
  X <- rbind(D,C); rr <- c(rep(replicates,nrow(D)),rep(check_replicates,nrow(C)))
  ids <- rep(seq_len(nrow(X)),rr); out <- X[ids,,drop=FALSE]
  out$.point <- ids; out$.replicate <- sequence(rr)
  out$.role <- ifelse(ids <= nrow(D), "design", "check")
  if (randomize) { set.seed(seed); out <- out[sample.int(nrow(out)),,drop=FALSE] }
  rownames(out) <- NULL; out$.run <- seq_len(nrow(out))
  .mix_design_object(out, spec, paste0(design$type,"_runs"),
    list(parent_type = design$type, replicates = replicates, check_replicates = check_replicates,
         randomized = randomize, seed = seed))
}
