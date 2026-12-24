#' Bootstrap specification conformity and finite-support stability
#'
#' The bootstrap distribution of fitted means is distinguished from the
#' plug-in predictive distribution of a single new observation vector. For the
#' latter a Gaussian residual vector with the fitted covariance is added to
#' each refitted mean, using common random numbers across candidate locations.
#' Neither frequency is a certified process capability or confidence bound.
#' @param object A result from [mix_multiopt()] with explicit response limits.
#' @param B Attempted bootstrap replicates.
#' @param method Joint bootstrap method: residual, parametric or pairs.
#' @param type `future` computes both mean and future conformity; `mean` computes only mean conformity.
#' @param min_probability Minimum estimated joint conformity for risk-based selection.
#' @param near_tol Absolute score tolerance for near-optimal membership (desirability or total cost units).
#' @param pareto Compute finite-support Pareto membership by replicate (optional, bounded workload).
#' @param include_cost Include cost as a minimized Pareto objective.
#' @param seed Nonnegative integer seed; caller RNG state is restored.
#' @param workers Number of workers for joint refits.
#' @return List of spatially indexed marginal and joint probabilities, bootstrap mean SE, predictive SD, stability, risk selection, diagnostics and bootstrap object.
#' @export
mix_conformity <- function(object, B=1000L, method=c("parametric","residual","pairs"),
                           type=c("future","mean"), min_probability=.95, near_tol=.01,
                           pareto=FALSE, include_cost=FALSE, seed=1L, workers=1L) {
  method <- match.arg(method); type <- match.arg(type)
  B <- .mix_count(B,"B",2L,100000L); seed <- .mix_count(seed,"seed",0L,.Machine$integer.max)
  scalar <- function(x) is.numeric(x)&&length(x)==1L&&is.finite(x)
  flag <- function(x) is.logical(x)&&length(x)==1L&&!is.na(x)
  if(!scalar(min_probability)||min_probability<0||min_probability>1||!scalar(near_tol)||near_tol<0||!flag(pareto)||!flag(include_cost)) .mix_stop("Invalid probability, near-optimal tolerance or Pareto options.")
  if(!inherits(object,"mix_multiopt")) .mix_stop("Supply a mix_multiopt object.")
  fits <- object$fits; resp <- names(fits); m <- length(fits)
  tab <- object$candidate_results; k <- nrow(tab); comp <- object$spec$components
  limits <- object$limits[resp,,drop=FALSE]
  if(!any(is.finite(limits))) .mix_stop("Supply at least one explicit finite response specification in mix_multiopt().")
  if(B*as.double(k)*m>5e7) .mix_stop("Conformity workload exceeds 50 million candidate-response-replicate cells; reduce B or support size.")
  if(pareto && (k>500L || B*as.double(k)^2>5e7)) .mix_stop("Pareto stability workload too large; reduce B or support size, or disable pareto.")
  if(include_cost && (!pareto || any(!is.finite(tab$.cost)))) .mix_stop("Cost Pareto requires pareto=TRUE and finite candidate costs.")
  if(type=="future" && !all(vapply(fits,function(f) identical(f$X,fits[[1L]]$X),logical(1)))) .mix_stop("Future conformity requires a common model matrix for joint residual covariance; use type='mean' for different bases.")
  boot <- mix_multi_bootstrap(object,B=B,method=method,seed=seed,workers=workers)
  good <- which(boot$status$status %in% c("ok","no_feasible_candidate"))
  n <- length(good)
  if(n<2L) .mix_stop("Fewer than two evaluated joint refits; conformity unavailable.")
  nd <- boot$candidates
  reserved <- c("candidate_id","mean_probability","mean_mcse","future_probability","future_mcse",
    "mean_probability_half","future_probability_half","feasible_frequency","near_optimum_frequency",
    "near_given_feasible_rep","pareto_frequency","pareto_given_feasible_rep","optimum_frequency",
    "nominal_desirability","cost","risk_pass",".x",".y",".value")
  if(any(names(nd)%in%reserved)) .mix_stop("A component or process name conflicts with conformity output columns.")
  xx <- lapply(fits,function(f) .mix_new_basis(f,nd))
  idx <- split(seq_len(ncol(boot$coefficient_draws)),rep(seq_len(m),vapply(xx,ncol,integer(1))))
  noff <- vapply(resp,function(nm) if(nm %in% names(object$offset_values)) object$offset_values[[nm]] else 0,numeric(1))
  had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had) old <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  predictive_seed <- as.integer((as.double(seed)+104729) %% .Machine$integer.max)
  set.seed(predictive_seed)
  root <- NULL
  if(type=="future") {
    eg <- eigen(boot$residual_covariance,symmetric=TRUE)
    if(any(eg$values < -1e-10*max(1,max(abs(eg$values))))) .mix_stop("Invalid residual covariance.")
    root <- diag(sqrt(pmax(eg$values,0)),nrow=m)%*%t(eg$vectors)
  }
  blank <- matrix(0,k,m,dimnames=list(NULL,resp))
  mu <- ss <- cnt <- future_cnt <- blank
  joint <- future_joint <- eligible_count <- near <- front <- numeric(k)
  half_joint <- half_future <- numeric(k); half <- floor(n/2)
  feasible_reps <- 0L
  passes <- function(Y,tol=0) sweep(Y,2L,limits[,1L]-tol,">=") & sweep(Y,2L,limits[,2L]+tol,"<=")
  targets <- vapply(object$settings[resp],function(s) s$target %||% NA_real_,numeric(1))
  rt <- object$response_tol %||% 1e-7; ot <- object$opt_tol %||% 1e-7
  budget_pass <- if(is.null(object$budget)) rep(TRUE,k) else tab$.cost<=object$budget+ot
  desirability <- function(Y) {
    D <- do.call(cbind,lapply(seq_len(m),function(j) {
      s <- object$settings[[resp[j]]]
      .mix_desirability(Y[,j],object$goals[[resp[j]]],s$low,s$high,s$target,s$weight %||% 1,
                       s$weight_low %||% (s$weight %||% 1),s$weight_high %||% (s$weight %||% 1))
    }))
    .mix_multi_geomean(D,object$response_weights[resp])
  }
  for(h in seq_along(good)) {
    b <- boot$coefficient_draws[good[h],]
    Y <- do.call(cbind,lapply(seq_len(m),function(j) drop(xx[[j]]%*%b[idx[[j]]])+noff[j]))
    if(any(!is.finite(Y))) .mix_stop("Nonfinite reconstructed prediction.")
    delta <- Y-mu; mu <- mu+delta/h; ss <- ss+delta*(Y-mu)
    pass <- passes(Y); cnt <- cnt+pass; joint <- joint+(rowSums(pass)==m)
    if(type=="future") {
      future <- sweep(Y,2L,drop(matrix(stats::rnorm(m),1L,m)%*%root),"+")
      fp <- passes(future); future_cnt <- future_cnt+fp; future_joint <- future_joint+(rowSums(fp)==m)
    }
    if(h==half) {half_joint <- joint; half_future <- future_joint}
    # Stability uses the original optimization's tolerances and all hard constraints.
    D <- desirability(Y); ep <- budget_pass & rowSums(passes(Y,rt))==m
    if(!is.null(object$min_desirability)) ep <- ep & D>=object$min_desirability-ot
    ids <- which(ep); eligible_count <- eligible_count+ep
    if(length(ids)) {
      feasible_reps <- feasible_reps+1L
      score <- if(object$objective=="cost") -tab$.cost else D
      selected <- ids[max(score[ids])-score[ids]<=near_tol]; near[selected] <- near[selected]+1
      if(pareto) {
        Z <- .mix_objective_utility(Y[ids,,drop=FALSE],object$goals[resp],targets)
        if(include_cost) Z <- cbind(Z,-tab$.cost[ids])
        ii <- ids[.mix_nondominated(Z)]; front[ii] <- front[ii]+1
      }
    }
  }
  mc <- function(p) sqrt(p*(1-p)/n)
  mean_se <- sqrt(pmax(ss/(n-1),0))
  future_sd <- if(type=="future") sqrt(sweep(mean_se^2,2L,diag(boot$residual_covariance),"+")) else matrix(NA_real_,k,m)
  pmean <- joint/n; pfuture <- if(type=="future") future_joint/n else rep(NA_real_,k)
  future_p <- if(type=="future") future_cnt/n else matrix(NA_real_,k,m)
  marg <- data.frame(candidate_id=rep(seq_len(k),times=m),response=rep(resp,each=k),
                     fitted_mean=as.vector(as.matrix(tab[,resp,drop=FALSE])),bootstrap_mean=as.vector(mu),
                     mean_se=as.vector(mean_se),future_sd=as.vector(future_sd),
                     mean_probability=as.vector(cnt/n),mean_mcse=as.vector(mc(cnt/n)),
                     future_probability=as.vector(future_p),future_mcse=as.vector(mc(future_p)))
  cond <- function(z) if(feasible_reps) z/feasible_reps else rep(NA_real_,k)
  map <- cbind(data.frame(candidate_id=seq_len(k)),nd,data.frame(
    mean_probability=pmean,mean_mcse=mc(pmean),future_probability=pfuture,future_mcse=mc(pfuture),
    mean_probability_half=half_joint/half,future_probability_half=if(type=="future") half_future/half else rep(NA_real_,k),
    feasible_frequency=eligible_count/n,near_optimum_frequency=near/n,near_given_feasible_rep=cond(near),
    pareto_frequency=if(pareto) front/n else rep(NA_real_,k),pareto_given_feasible_rep=if(pareto) cond(front) else rep(NA_real_,k),
    optimum_frequency=boot$selection$count/n,nominal_desirability=tab$overall_desirability,cost=tab$.cost))
  # Chance constraint replaces response-mean bounds only; budget and nominal
  # minimum desirability still apply. This is a finite-support plug-in rule.
  prob <- if(type=="future") pfuture else pmean
  risk_pass <- budget_pass & prob>=min_probability
  if(!is.null(object$min_desirability)) risk_pass <- risk_pass & tab$overall_desirability>=object$min_desirability-ot
  ids <- which(risk_pass); score <- if(object$objective=="cost") -tab$.cost else tab$overall_desirability
  chosen <- if(length(ids)) ids[max(score[ids])-score[ids]<=ot] else integer()
  map$risk_pass <- risk_pass
  structure(list(map=map,marginal=marg,spec=object$spec,risk_selected=map[chosen,,drop=FALSE],
       risk_status=if(length(chosen)) "finite_support_solution" else "no_candidate_passes_probability",
       diagnostics=list(B=B,evaluated=n,failed=B-n,feasible_replicates=feasible_reps,
                        half_evaluated=half,type=type,predictive_seed=predictive_seed,
                        min_probability=min_probability,near_tol=near_tol,pareto=pareto,include_cost=include_cost,
                        exact_specification_bounds=TRUE,global_certificate=FALSE),bootstrap=boot),class="mix_conformity")
}
