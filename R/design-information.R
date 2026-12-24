# Strict information factorization. No truncated inverse for design criteria.
.mix_design_factor <- function(X, tol = 1e-9) {
  if (!is.matrix(X) || !is.numeric(X) || !length(X) || any(!is.finite(X)))
    .mix_stop("Design matrix must be nonempty and finite.")
  p <- ncol(X); n <- nrow(X)
  s <- svd(X, nu = 0L, nv = min(n,p))
  rank <- sum(s$d > max(s$d)*tol)
  if (rank < p) return(list(rank=rank, p=p, n=n, full_rank=FALSE))
  B <- sweep(s$v, 2L, s$d, "/")
  list(rank=rank, p=p, n=n, full_rank=TRUE, inverse=tcrossprod(B),
       factor=B, logdet=2*sum(log(s$d)), singular_values=s$d,
       condition=max(s$d)/min(s$d))
}

.mix_design_variance <- function(F, B) rowSums((F %*% B)^2)

# Independent, unprojected integration sample, with a bounded rejection budget.
.mix_integration_sample <- function(spec, n = 1000L, seed = 11L) {
  n <- .mix_count(n, "integration_n", 2L, 100000L)
  if (any(spec$upper-spec$lower <= spec$tol) ||
      sum(spec$lower) >= spec$total-spec$tol || sum(spec$upper) <= spec$total+spec$tol)
    .mix_stop("Region has reduced dimension; supply an explicit integration set in its affine hull.")
  if (identical(spec$region$type, "polytope") &&
      choose(2*spec$q+nrow(spec$A), spec$q-1L) <= 250000) {
    V <- as.matrix(mix_vertices(spec))
    if (!nrow(V) || qr(sweep(V,2L,colMeans(V),"-"),tol=1e-8)$rank < spec$q-1L)
      .mix_stop("Region has reduced dimension; supply an explicit integration set in its affine hull.")
  }
  had_seed <- exists(".Random.seed", envir=.GlobalEnv, inherits=FALSE)
  if (had_seed) old_seed <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if (had_seed) assign(".Random.seed",old_seed,envir=.GlobalEnv) else
    if (exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  X <- .mix_uniform_feasible(spec,n,seed,max_batches=30L)
  if (nrow(X) != n) .mix_stop("Uniform rejection sample incomplete; supply an explicit integration set for this region.")
  X
}

.mix_eval_data <- function(x, spec, process = NULL, process_levels = NULL) {
  x <- as.data.frame(x,check.names=FALSE)
  if (!all(spec$components %in% names(x)) || !nrow(x) ||
      nrow(.mix_filter_feasible(x,spec)) != nrow(x)) .mix_stop("Evaluation/candidate set must contain feasible mixtures.")
  if (length(process) && !all(process %in% names(x))) {
    if (any(process %in% names(x)) || is.null(process_levels)) .mix_stop("Supply all process variables in evaluation data.")
    x <- merge(x,process_levels,by=NULL)
  }
  x
}
