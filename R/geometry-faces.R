#' Enumerate faces of a constrained mixture polytope
#'
#' Intersects vertex sets of supporting inequalities, removing duplicate sets.
#' Includes the entire region and zero-dimensional faces. Centroids are means
#' of vertices, not necessarily uniform-volume centroids. Curved regions are
#' unsupported. The enumeration may grow exponentially.
#' @param spec A polytope mixture specification.
#' @param dimensions Optional nonnegative integer dimensions to return.
#' @param max_faces Maximum number of distinct face sets to enumerate.
#' @param max_combinations Maximum number of active sets for vertex enumeration.
#' @return List with vertices, face index table, vertex index sets, centroid
#'   table and affine dimension. Face IDs align across the returned tables.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' mix_faces(sp, dimensions = 1)$centroids
#' @export
mix_faces <- function(spec, dimensions = NULL, max_faces = 50000L,
                      max_combinations = 250000L) {
  stopifnot(inherits(spec, "mix_spec"))
  if (length(max_faces) != 1L || !is.numeric(max_faces) || !is.finite(max_faces) ||
      max_faces < 1 || max_faces != floor(max_faces)) .mix_stop("max_faces must be a positive integer.")
  if (!is.null(dimensions) && (!is.numeric(dimensions) || any(!is.finite(dimensions)) ||
      any(dimensions < 0 | dimensions != floor(dimensions)))) .mix_stop("dimensions must be nonnegative integers.")
  V <- mix_vertices(spec, max_combinations = max_combinations)
  if (!nrow(V)) .mix_stop("No feasible vertices found.")
  X <- as.matrix(V); q <- spec$q
  A <- rbind(diag(q), -diag(q), spec$A)
  b <- c(spec$upper, -spec$lower, spec$b)
  norm <- sqrt(rowSums(A^2)); norm[norm == 0] <- 1
  active <- abs(sweep((A / norm) %*% t(X), 1L, b / norm, "-")) <= spec$tol
  supports <- lapply(seq_len(nrow(active)), function(i) which(active[i, ]))
  supports <- Filter(function(i) length(i) > 0L && length(i) < nrow(X), supports)
  key <- function(i) paste(i, collapse = ",")
  supports <- supports[!duplicated(vapply(supports, key, character(1)))]
  sets <- list(seq_len(nrow(X)))
  seen <- new.env(hash = TRUE, parent = emptyenv())
  assign(key(sets[[1L]]), TRUE, envir = seen)
  k <- 1L
  while (k <= length(sets)) {
    for (s in supports) {
      ids <- intersect(sets[[k]], s)
      if (!length(ids) || length(ids) == length(sets[[k]])) next
      id <- key(ids)
      if (exists(id, envir = seen, inherits = FALSE)) next
      if (length(sets) >= max_faces) .mix_stop("Face enumeration exceeded max_faces; increase limit or simplify the region.")
      assign(id, TRUE, envir = seen)
      sets[[length(sets) + 1L]] <- ids
    }
    k <- k + 1L
  }
  dim_face <- function(ids) {
    if (length(ids) == 1L) return(0L)
    W <- sweep(X[ids, , drop = FALSE], 2L, X[ids[1L], ], "-")
    as.integer(sum(svd(W, nu = 0L, nv = 0L)$d > spec$tol * sqrt(length(ids))))
  }
  dims <- vapply(sets, dim_face, integer(1))
  dimension <- dims[1L]
  keep <- if (is.null(dimensions)) seq_along(sets) else which(dims %in% dimensions)
  keep <- keep[order(dims[keep], keep)]
  sets <- sets[keep]; dims <- dims[keep]
  ids <- seq_along(sets)
  C <- matrix(numeric(), nrow = 0L, ncol = q)
  if (length(sets)) C <- do.call(rbind, lapply(sets, function(i) colMeans(X[i, , drop = FALSE])))
  C <- stats::setNames(as.data.frame(C, check.names = FALSE), spec$components)
  list(vertices = V, faces = data.frame(face_id = ids, dimension = dims,
       n_vertices = lengths(sets)), vertex_ids = sets,
       centroids = C, affine_dimension = dimension)
}

#' Cornell componentwise symmetric-simplex transformation
#'
#' Implements Cornell (2002), section 4.12, equations 4.66--4.70, in
#' original mixture units. The design variables must sum to one. The mapping
#' may yield infeasible rows; no silent clipping or projection is performed.
#' @param z Matrix, data frame or vector of unit-sum design coordinates.
#' @param spec Mixture specification.
#' @param restricted Names of components mapped by their lower and upper bounds;
#'   at least one remaining component is required for the residual allocation.
#' @param infeasible Policy: error, drop, or report all raw rows with flags.
#' @return List with data, row diagnostics and the design-coordinate range.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"), lower = c(.1,.2,0), upper = c(.6,.8,.7))
#' z <- rbind(c(.75,.125,.125), c(.5,.5,0), c(0,.5,.5))
#' mix_symmetric_transform(z, sp, c("A","B"), infeasible = "report")
#' @export
mix_symmetric_transform <- function(z, spec, restricted, infeasible = c("error", "drop", "report")) {
  stopifnot(inherits(spec, "mix_spec"))
  infeasible <- match.arg(infeasible)
  Z <- .mix_geometry_matrix(z, spec)
  if (any(Z < -spec$tol | Z > 1 + spec$tol) || any(abs(rowSums(Z) - 1) > spec$tol))
    .mix_stop("Design coordinates must be nonnegative and sum to one.")
  if (!is.character(restricted) || !length(restricted) || anyDuplicated(restricted) ||
      !all(restricted %in% spec$components) || length(restricted) >= spec$q)
    .mix_stop("restricted must name a nonempty proper subset of components.")
  i <- match(restricted, spec$components); j <- setdiff(seq_len(spec$q), i)
  B <- min(Z); Bp <- max(Z)
  if (Bp - B <= spec$tol) .mix_stop("Design-coordinate range is degenerate.")
  X <- matrix(NA_real_, nrow(Z), spec$q)
  X[, i] <- sweep(sweep((Z[, i, drop = FALSE] - B)/(Bp-B), 2L,
                       spec$upper[i]-spec$lower[i], "*"), 2L, spec$lower[i], "+")
  remaining <- spec$total - rowSums(X[, i, drop = FALSE])
  denominator <- rowSums(Z[, j, drop = FALSE])
  good <- denominator > spec$tol
  if (any(good)) X[good, j] <- sweep(Z[good, j, drop = FALSE], 1L, remaining[good]/denominator[good], "*")
  # The equation has no defined residual ratio at zero denominator. When
  # residual is also zero the only nonnegative allocation is the zero vector.
  zero <- !good & abs(remaining) <= spec$tol
  if (any(zero)) X[zero, j] <- 0
  feasible <- apply(X, 1L, .mix_feasible, spec = spec)
  reason <- ifelse(feasible, "ok", ifelse(!good & !zero, "undefined_residual_ratio", "constraint_violation"))
  if (infeasible == "error" && any(!feasible)) .mix_stop("Symmetric mapping produced infeasible rows: ", paste(which(!feasible), collapse = ", "), ". Use report or drop to inspect.")
  D <- stats::setNames(as.data.frame(X, check.names = FALSE), spec$components)
  list(data = if (infeasible == "drop") D[feasible, , drop = FALSE] else D,
       diagnostics = data.frame(input_row = seq_len(nrow(Z)), feasible = feasible, reason = reason),
       B = B, B_prime = Bp, restricted = restricted)
}

.mix_geometry_matrix <- function(x, spec) {
  if (is.atomic(x) && is.null(dim(x))) {
    X <- matrix(x, nrow = 1L, dimnames = list(NULL, names(x)))
  } else X <- as.matrix(x)
  if (!is.numeric(X) || !nrow(X) || ncol(X) != spec$q || any(!is.finite(X)))
    .mix_stop("Expected finite numeric coordinates with one column per component.")
  if (!is.null(colnames(X))) {
    if (anyDuplicated(colnames(X)) || !setequal(colnames(X), spec$components))
      .mix_stop("Coordinate names must match the mixture components.")
    X <- X[, spec$components, drop = FALSE]
  }
  X
}
