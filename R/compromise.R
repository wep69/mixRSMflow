# Orient all objectives so larger is better, without rescaling their native units.
.mix_objective_utility <- function(Y, directions, targets=NULL) {
  Z <- as.matrix(Y)
  if (!is.numeric(Z) || !ncol(Z) || any(!is.finite(Z)) ||
      length(directions)!=ncol(Z) || anyNA(directions) ||
      any(!directions %in% c("maximize","minimize","target"))) .mix_stop("Invalid finite objective matrix or directions.")
  for (j in seq_len(ncol(Z))) {
    if (directions[j]=="minimize") Z[,j] <- -Z[,j]
    if (directions[j]=="target") {
      if (length(targets)!=ncol(Z) || !is.finite(targets[j])) .mix_stop("A finite target is required for each target objective.")
      Z[,j] <- -abs(Z[,j]-targets[j])
    }
  }
  if(any(!is.finite(Z))) .mix_stop("Objective transformation overflowed.")
  Z
}

# Exact dominance on finite support. Lexicographic order ensures a later row
# cannot dominate an earlier row. Retain equivalent alternatives.
.mix_nondominated <- function(Z) {
  if (!nrow(Z)) return(integer())
  ord <- do.call(order,c(lapply(seq_len(ncol(Z)),function(j) -Z[,j]),list(method="radix")))
  keep <- integer()
  for (i in ord) {
    dominated <- FALSE
    if(length(keep)) {
      diff <- sweep(Z[keep,,drop=FALSE],2L,Z[i,],"-")
      dominated <- any(rowSums(diff>=0)==ncol(Z) & rowSums(diff>0)>0L)
    }
    if(!dominated) keep <- c(keep,i)
  }
  sort(keep)
}

.mix_compromise_scores <- function(U,w) {
  # Min-max oriented utilities on a fixed support; constant criteria excluded.
  D <- 1-U
  loss <- drop(D%*%w)
  ideal <- sqrt(drop((D^2)%*%w))
  plus <- sqrt(rowSums(sweep(D,2L,w,"*")^2))
  minus <- sqrt(rowSums(sweep(U,2L,w,"*")^2))
  topsis <- ifelse(plus+minus>0,minus/(plus+minus),1)
  cbind(loss=loss,ideal_distance=ideal,topsis=topsis)
}

#' Finite-support Pareto compromise and weight sensitivity
#' @param object A `mix_multiopt` result with candidate predictions and feasibility flags.
#' @param include_cost Include total ingredient cost as an additional minimized objective.
#' @param weights Positive finite named objective weights; default equal. Use `.cost` for cost.
#' @param epsilon Optional named lower bounds on oriented utilities: response for maximize, negative response for minimize, negative absolute deviation for target, negative cost for `.cost`.
#' @param primary Optional objective name to maximize in oriented units after epsilon filtering.
#' @param weight_scenarios Optional numeric matrix or data frame with named objective columns and one positive weight vector per row.
#' @param tie_tol Nonnegative absolute tolerance on normalized compromise scores (and native units for primary ties).
#' @return List of candidate scores, Pareto alternatives, selected row IDs, epsilon solution, normalization, and weight sensitivity. No continuous global optimality claim.
#' @details The loss is weighted L1 shortfall from the ideal and ideal distance is weighted L2 distance. TOPSIS uses range-normalized utilities with weighted coordinates, a stated variant of the vector-normalized method. Constant objectives are removed before weight normalization; if all are constant every candidate ties. The scale is fixed using the original feasible support before epsilon filtering. All tied nondominated candidates are retained. Scenario counts are not probabilities. Existing hard constraints and desirability threshold are inherited from the input object.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' d$z <- with(d, 5*A + 3*B + 2*C) + rep(c(.05, -.05), nrow(d)/2)
#' mf <- mix_multi_fit(c("y", "z"), d, sp, model = "scheffe_linear")
#' op <- mix_multiopt(mf, c(y = "maximize", z = "minimize"),
#'   list(y = list(low = 1, high = 6), z = list(low = 1, high = 6)),
#'   resolution = 5, random_candidates = 0)
#' mix_compromise(op)$selected
#' @export
mix_compromise <- function(object,include_cost=FALSE,weights=NULL,epsilon=NULL,primary=NULL,
                           weight_scenarios=NULL,tie_tol=1e-10) {
  if(!inherits(object,"mix_multiopt") || !is.data.frame(object$candidate_results)) .mix_stop("object must be a mix_multiopt result.")
  if(!is.logical(include_cost) || length(include_cost)!=1L || is.na(include_cost) ||
     !is.numeric(tie_tol) || length(tie_tol)!=1L || !is.finite(tie_tol) || tie_tol<0) .mix_stop("Invalid include_cost or tie_tol.")
  tab <- object$candidate_results; resp <- names(object$goals); goals <- unname(object$goals)
  if(!length(resp) || anyDuplicated(resp) || !all(c(resp,"feasible") %in% names(tab))) .mix_stop("Invalid candidate results.")
  reserved <- c(".candidate_id",".pareto",".loss",".ideal_distance",".topsis",".epsilon_pass")
  if(any(reserved %in% names(tab))) .mix_stop("Candidate names collide with compromise result columns.")
  ids <- which(tab$feasible %in% TRUE)
  if(!length(ids)) .mix_stop("No feasible candidate on the supplied support.")
  targets <- vapply(object$settings[resp],function(s) s$target %||% NA_real_,numeric(1))
  Y <- as.matrix(tab[ids,resp,drop=FALSE])
  if(include_cost) {
    if(!".cost" %in% names(tab) || any(!is.finite(tab$.cost[ids]))) .mix_stop("Finite costs required on all feasible candidates.")
    Y <- cbind(Y,.cost=tab$.cost[ids]); goals <- c(goals,"minimize"); targets <- c(targets,NA_real_)
  }
  Z <- .mix_objective_utility(Y,goals,targets); nm <- colnames(Z)
  lo <- apply(Z,2L,min); hi <- apply(Z,2L,max); span <- hi-lo
  if(any(!is.finite(span))) .mix_stop("Objective range overflowed.")
  active <- span>0
  U <- matrix(1,nrow(Z),ncol(Z),dimnames=dimnames(Z))
  if(any(active)) U[,active] <- sweep(sweep(Z[,active,drop=FALSE],2L,lo[active],"-"),2L,span[active],"/")
  norm_weights <- function(w) {
    if(!is.numeric(w) || length(w)!=length(nm) || any(!is.finite(w)|w<=0) ||
       is.null(names(w)) || anyDuplicated(names(w)) || !setequal(names(w),nm)) .mix_stop("Weights must be positive and named for every objective.")
    w <- w[nm]; w[!active] <- 0
    if(any(active)) {w <- w/max(w); w <- w/sum(w); if(any(w[active]==0)) .mix_stop("Excessive weight range.")}
    w
  }
  w <- norm_weights(weights %||% stats::setNames(rep(1,length(nm)),nm))
  pass <- rep(TRUE,nrow(Z))
  if(!is.null(epsilon)) {
    if(!is.numeric(epsilon) || !length(epsilon) || is.null(names(epsilon)) || anyDuplicated(names(epsilon)) || any(!names(epsilon) %in% nm) || any(!is.finite(epsilon))) .mix_stop("epsilon must be finite named oriented lower bounds.")
    pass <- rowSums(sweep(Z[,names(epsilon),drop=FALSE],2L,epsilon,">="))==length(epsilon)
  }
  if(!is.null(primary) && (!is.character(primary) || length(primary)!=1L || is.na(primary) || !primary %in% nm)) .mix_stop("Invalid primary objective.")
  eligible <- which(pass)
  front <- eligible[.mix_nondominated(Z[eligible,,drop=FALSE])]
  scores <- .mix_compromise_scores(U,w)
  select <- function(S,method) {
    if(!length(front)) return(integer())
    v <- S[front,method]; if(method!="topsis") v <- -v
    ids[front[max(v)-v<=tie_tol]]
  }
  methods <- colnames(scores)
  selected <- stats::setNames(lapply(methods,function(m) select(scores,m)),methods)
  eps_best <- if(!is.null(primary) && length(front)) ids[front[max(Z[front,primary])-Z[front,primary]<=tie_tol]] else integer()
  outtab <- tab[ids,,drop=FALSE]
  outtab$.candidate_id <- ids; outtab$.pareto <- seq_along(ids) %in% front; outtab$.epsilon_pass <- pass
  outtab$.loss <- scores[,"loss"]; outtab$.ideal_distance <- scores[,"ideal_distance"]; outtab$.topsis <- scores[,"topsis"]
  sensitivity <- data.frame(scenario=integer(),method=character(),candidate_id=integer())
  scenario_weights <- NULL
  if(!is.null(weight_scenarios)) {
    W <- as.matrix(weight_scenarios)
    if(!is.numeric(W) || !nrow(W) || nrow(W)>1000L || ncol(W)!=length(nm) || is.null(colnames(W)) || anyDuplicated(colnames(W)) || !setequal(colnames(W),nm)) .mix_stop("Provide 1--1000 numeric weight scenarios with objective column names.")
    scenario_weights <- do.call(rbind,lapply(seq_len(nrow(W)),function(i) norm_weights(W[i,])))
    if(length(front)) sensitivity <- do.call(rbind,lapply(seq_len(nrow(W)),function(i) {
      S <- .mix_compromise_scores(U,scenario_weights[i,]); do.call(rbind,lapply(methods,function(m) {
        chosen <- select(S,m); data.frame(scenario=rep(i,length(chosen)),method=rep(m,length(chosen)),candidate_id=chosen)
      }))
    }))
  }
  list(status=if(length(front)) "finite_support_solution" else "no_candidate_passes_epsilon",
       candidates=outtab,pareto=outtab[front,,drop=FALSE],selected=selected,epsilon_selected=eps_best,
       weights=w,normalization=data.frame(objective=nm,oriented_min=lo,oriented_max=hi,active=active,row.names=NULL),
       oriented_utility=Z,scenario_weights=scenario_weights,sensitivity=sensitivity,
       include_cost=include_cost,epsilon=epsilon,primary=primary,global_certificate=FALSE)
}
