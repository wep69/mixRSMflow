#' Fit several responses using a shared mixture specification
#' @param responses Character vector of response columns.
#' @param data Data frame or `mix_design`.
#' @param spec Mixture specification.
#' @param ... Arguments passed to [mix_fit()].
#' @return A `mix_multi_fit` object.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("multiresponse", n_rep = 2, seed = 22)
#' mf <- mix_multi_fit(c("quality", "stability"), d, sp, model = "scheffe_quadratic")
#' mf
#' @export
mix_multi_fit <- function(responses,data,spec=NULL,...) {
  responses<-as.character(responses);.mix_check_names(responses,"responses")
  fits<-lapply(responses,function(r)mix_fit(r,data=data,spec=spec,...));names(fits)<-responses
  out<-list(fits=fits,responses=responses,spec=fits[[1]]$spec,data=.mix_extract_data(data));class(out)<-"mix_multi_fit";out
}

# Cornell (2002), equations 8.84--8.86; weighted geometric mean is an extension.
.mix_desirability <- function(y,goal,low=NULL,high=NULL,target=NULL,weight=1,
                              weight_low=weight,weight_high=weight) {
  scalar <- function(x) is.numeric(x) && length(x)==1L && is.finite(x)
  if (length(goal)!=1L || !goal %in% c("maximize","minimize","target") ||
      !all(vapply(list(weight,weight_low,weight_high),scalar,logical(1))) ||
      any(c(weight,weight_low,weight_high)<=0) || !scalar(low) || !scalar(high) || low>=high || !is.finite(high-low))
    .mix_stop("Desirability requires a valid goal, finite low < high and positive weights.")
  clip <- function(x) pmin(1,pmax(0,x))
  if(goal=="maximize") return(clip((y-low)/(high-low))^weight)
  if(goal=="minimize") return(clip((high-y)/(high-low))^weight)
  if(!scalar(target) || target<=low || target>=high) .mix_stop("Target must lie strictly between low and high.")
  pmin(clip((y-low)/(target-low))^weight_low,
       clip((high-y)/(high-target))^weight_high)
}

.mix_multi_geomean <- function(D, rw) {
  D <- as.matrix(D)
  out <- exp(drop(log(D)%*%rw))
  out[rowSums(D==0,na.rm=TRUE)>0L] <- 0
  out[rowSums(!is.finite(D))>0L] <- NA_real_
  out
}

.mix_pareto <- function(Y,directions,targets=NULL) {
  .mix_nondominated(.mix_objective_utility(Y,directions,targets))
}

#' Multiresponse desirability, constraints, and Pareto optimization
#'
#' @param object A `mix_multi_fit` object or named list of `mix_fit` objects.
#' @param goals Named character vector (`maximize`, `minimize`, `target`).
#' @param settings Named list; each response entry contains `low`, `high`, and optionally `target`, `weight`, `weight_low`, `weight_high`. The last two are separate target-side exponents.
#' @param response_weights Relative weights in the geometric mean of desirabilities.
#' @param constraints Optional named list of response bounds such as `list(y1=c(min=5,max=10))`.
#' @param resolution Feasible-grid resolution.
#' @param random_candidates Number of random feasible points.
#' @param seed Random seed.
#' @param method `grid` (legacy default) or `hybrid` multi-start chord refinement.
#' @param objective `desirability` or `cost`; cost requires explicit response constraints.
#' @param costs Named finite nonnegative unit costs for all ingredients.
#' @param amount Positive total quantity; must match fixed mixture-amount settings when costs are used.
#' @param budget Optional maximum total ingredient cost; requires costs.
#' @param min_desirability Optional minimum global desirability in [0,1].
#' @param process_values Named fixed numeric settings for the union of process variables; required when present.
#' @param offset_values Named fixed offsets for fitted responses with offsets.
#' @param n_starts Number of diverse starting points for hybrid search.
#' @param max_iter Maximum refinement sweeps per start.
#' @param line_points Number of sampled points per chord.
#' @param opt_tol Numerical refinement tolerance (also absolute cost/desirability constraint tolerance).
#' @param response_tol Absolute tolerance for response bounds.
#' @param compute_pareto Compute finite-support response Pareto set; can be expensive.
#' @return A `mix_multiopt` object with best composition, individual and global desirabilities, overlay diagnostics, cost and search status. Pareto set is conditional on sampled feasible support.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("multiresponse", n_rep = 2, seed = 23)
#' mf <- mix_multi_fit(c("quality", "stability"), d, sp, model = "scheffe_quadratic")
#' goals <- c(quality = "maximize", stability = "maximize")
#' settings <- list(quality = list(low = min(d$quality), high = max(d$quality)),
#'                  stability = list(low = min(d$stability), high = max(d$stability)))
#' mo <- mix_multiopt(mf, goals, settings, resolution = 8, random_candidates = 50)
#' mo$composition
#' @export
mix_multiopt <- function(object,goals,settings,response_weights=NULL,constraints=NULL,
                         resolution=25L,random_candidates=5000L,seed=1L,
                         method=c("grid","hybrid"),objective=c("desirability","cost"),
                         costs=NULL,amount=1,budget=NULL,min_desirability=NULL,
                         process_values=NULL,offset_values=NULL,n_starts=5L,max_iter=12L,
                         line_points=9L,opt_tol=1e-7,response_tol=1e-7,compute_pareto=TRUE) {
  method <- match.arg(method); objective <- match.arg(objective)
  fits <- if(inherits(object,"mix_multi_fit")) object$fits else object
  if(!is.list(fits) || !length(fits) || any(!vapply(fits,inherits,logical(1),"mix_fit"))) .mix_stop("object must contain named mix_fit objects.")
  resp <- names(fits); .mix_check_names(resp,"response names")
  if(!is.character(goals) || anyDuplicated(names(goals)) || !setequal(names(goals),resp) || anyNA(goals) || any(!goals %in% c("maximize","minimize","target"))) .mix_stop("Valid goals must be named for every response.")
  goals <- goals[resp]; spec <- fits[[1L]]$spec
  keys <- c("components","total","lower","upper","A","b","region","tol")
  if(!all(vapply(fits,function(f) identical(f$spec[keys],spec[keys]),logical(1)))) .mix_stop("All responses must use the same mixture region.")
  pn <- unique(unlist(lapply(fits,function(f) f$process),use.names=FALSE))
  off_names <- resp[vapply(fits,function(f) !is.null(f$offset),logical(1))]
  named_numeric <- function(x, wanted) is.numeric(x) && length(x)==length(wanted) && !anyDuplicated(names(x)) && setequal(names(x),wanted) && all(is.finite(x))
  process_values <- process_values %||% numeric(); offset_values <- offset_values %||% numeric()
  if(!named_numeric(process_values,pn)) .mix_stop("Provide fixed process_values for all process variables.")
  if(!named_numeric(offset_values,off_names)) .mix_stop("Provide fixed offset_values for every offset response.")
  fixed <- lapply(resp,function(nm) .mix_opt_settings(fits[[nm]],process_values[fits[[nm]]$process],if(nm %in% off_names) offset_values[[nm]] else NULL)); names(fixed) <- resp
  scalar <- function(x) is.numeric(x) && length(x)==1L && is.finite(x)
  if(!scalar(amount) || amount<=0 || !scalar(opt_tol) || opt_tol<=0 || !scalar(response_tol) || response_tol<0 || !is.logical(compute_pareto) || length(compute_pareto)!=1L || is.na(compute_pareto)) .mix_stop("Invalid amount, tolerances or compute_pareto.")
  if(!is.null(min_desirability) && (!scalar(min_desirability) || min_desirability<0 || min_desirability>1)) .mix_stop("min_desirability must lie in [0,1].")
  if(!is.null(budget) && (!scalar(budget) || budget<0 || is.null(costs))) .mix_stop("Budget requires finite nonnegative costs and budget.")
  if(objective=="cost" && (is.null(costs) || !length(constraints))) .mix_stop("Cost objective requires costs and explicit response constraints.")
  if(!is.null(costs)) {
    if(!named_numeric(costs,spec$components) || any(costs<0)) .mix_stop("Costs must be finite, nonnegative and named for each component.")
    costs <- costs[spec$components]
    doses <- unlist(lapply(fits,function(f) if(!is.null(f$amount$column)) process_values[[f$amount$column]] else NULL))
    if(length(doses)) {
      if(missing(amount)) amount <- unname(doses[1L])
      if(amount<=0 || any(abs(amount-doses)>spec$tol*pmax(1,abs(doses)))) .mix_stop("Cost amount must match all fixed mixture-amount settings.")
    }
  }
  if(!is.list(settings) || anyDuplicated(names(settings)) || !setequal(names(settings),resp)) .mix_stop("Supply named desirability settings for every response.")
  settings <- settings[resp]
  desire <- function(Y) {
    D <- matrix(NA_real_,nrow(Y),length(resp),dimnames=list(NULL,resp))
    for(j in seq_along(resp)) {
      s <- settings[[j]]
      D[,j] <- .mix_desirability(Y[,j],goals[j],s$low,s$high,s$target,s$weight %||% 1,
                                 s$weight_low %||% (s$weight %||% 1),s$weight_high %||% (s$weight %||% 1))
    }
    D
  }
  for(s in settings) if(!is.list(s) || is.null(names(s)) || anyDuplicated(names(s)) || any(!names(s) %in% c("low","high","target","weight","weight_low","weight_high"))) .mix_stop("Invalid desirability settings.")
  for(s in settings) if(!is.null(s$target) && !scalar(s$target)) .mix_stop("Target must be a finite scalar.")
  invisible(desire(matrix(0,1L,length(resp))))
  rw <- response_weights %||% rep(1,length(resp))
  if(!is.null(names(rw))) {
    if(!named_numeric(rw,resp)) .mix_stop("Importance names must match responses.")
    rw <- rw[resp]
  }
  if(!is.numeric(rw) || length(rw)!=length(resp) || any(!is.finite(rw)|rw<=0)) .mix_stop("Provide positive finite response importances.")
  rw <- rw/max(rw); rw <- rw/sum(rw)
  if(any(rw==0)) .mix_stop("Response importances have excessive numerical range.")
  names(rw) <- resp
  limits <- matrix(c(rep(-Inf,length(resp)),rep(Inf,length(resp))),length(resp),2L,dimnames=list(resp,c("min","max")))
  if(!is.null(constraints)) {
    if(!is.list(constraints) || !length(constraints) || is.null(names(constraints)) || anyDuplicated(names(constraints)) || any(!names(constraints) %in% resp)) .mix_stop("Invalid response constraint names.")
    for(nm in names(constraints)) {
      rr <- constraints[[nm]]
      if(!is.numeric(rr) || !length(rr) || is.null(names(rr)) || anyDuplicated(names(rr)) || any(!names(rr) %in% c("min","max")) || any(!is.finite(rr))) .mix_stop("Invalid response constraint.")
      limits[nm,names(rr)] <- rr
      if(limits[nm,1L]>limits[nm,2L]) .mix_stop("Response minimum exceeds maximum.")
    }
  }
  reserved <- c("overall_desirability","feasible",".cost",".acceptable",".budget_pass",".desirability_pass",paste0(".d_",resp),paste0(".pass_",resp))
  if(anyDuplicated(c(spec$components,pn,resp,reserved))) .mix_stop("Component, process, response and reserved result names must be distinct.")
  n_starts <- .mix_count(n_starts,"n_starts",1L,100L); max_iter <- .mix_count(max_iter,"max_iter",1L,1000L)
  line_points <- .mix_count(line_points,"line_points",3L,1001L); seed <- .mix_count(seed,"seed",0L,.Machine$integer.max)
  had_seed <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had_seed) old_seed <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had_seed) assign(".Random.seed",old_seed,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  set.seed(seed)
  eval_at <- function(X) {
    X <- as.matrix(X); colnames(X) <- spec$components
    ok <- apply(X,1L,.mix_feasible,spec=spec)
    nd <- as.data.frame(X,check.names=FALSE)
    for(nm in pn) nd[[nm]] <- process_values[[nm]]
    Y <- matrix(NA_real_,nrow(X),length(resp),dimnames=list(NULL,resp))
    if(any(ok)) for(j in seq_along(resp)) Y[ok,j] <- mix_predict(fits[[j]],nd[ok,,drop=FALSE],new_offset=if(is.null(fixed[[j]]$offset)) NULL else rep(fixed[[j]]$offset,sum(ok)))$.prediction
    D <- desire(Y); overall <- .mix_multi_geomean(D,rw)
    co <- if(is.null(costs)) rep(NA_real_,nrow(X)) else drop(X%*%costs)*amount/spec$total
    # Signed margins: nonnegative means satisfied; scale by response ranges for restoration only.
    margins <- matrix(numeric(),nrow(X),0L); scales <- numeric()
    pass <- matrix(FALSE,nrow(X),length(resp),dimnames=list(NULL,resp))
    for(j in seq_along(resp)) {
      pass[,j] <- is.finite(Y[,j]) & Y[,j]>=limits[j,1L]-response_tol & Y[,j]<=limits[j,2L]+response_tol
      sc <- settings[[j]]$high-settings[[j]]$low
      if(is.finite(limits[j,1L])) {margins <- cbind(margins,Y[,j]-limits[j,1L]); scales <- c(scales,sc)}
      if(is.finite(limits[j,2L])) {margins <- cbind(margins,limits[j,2L]-Y[,j]); scales <- c(scales,sc)}
    }
    bp <- if(is.null(budget)) rep(TRUE,nrow(X)) else is.finite(co)&co<=budget+opt_tol
    dp <- if(is.null(min_desirability)) rep(TRUE,nrow(X)) else is.finite(overall)&overall>=min_desirability-opt_tol
    if(!is.null(budget)) {margins <- cbind(margins,budget-co); scales <- c(scales,max(1,budget))}
    if(!is.null(min_desirability)) {margins <- cbind(margins,overall-min_desirability); scales <- c(scales,1)}
    feasible <- ok & rowSums(pass)==length(resp) & bp & dp & is.finite(overall) & (is.null(costs)|is.finite(co))
    obj <- if(objective=="cost") -co else overall; obj[!feasible] <- -Inf
    violation <- if(ncol(margins)) rowSums(pmax(-sweep(margins,2L,scales,"/"),0)) else rep(0,nrow(X))
    violation[!ok | !is.finite(overall)] <- Inf
    # Also bracket the desirability knots, without treating them as hard constraints.
    for(j in seq_along(resp)) {
      knots <- c(settings[[j]]$low,settings[[j]]$high,settings[[j]]$target)
      for(knot in knots) margins <- cbind(margins,Y[,j]-knot)
    }
    if(ncol(margins)) colnames(margins) <- paste0("margin",seq_len(ncol(margins)))
    score <- data.frame(score=obj,violation=violation,feasible=feasible,margins,check.names=FALSE)
    list(nd=nd,Y=Y,D=D,overall=overall,cost=co,pass=pass,bp=bp,dp=dp,feasible=feasible,score=score)
  }
  score <- function(X) eval_at(X)$score
  crossing <- function(v) as.matrix(v[,grep("^margin",names(v)),drop=FALSE])
  restore <- function(X) {v <- score(X); v$score <- -v$violation; v}
  cand <- .mix_candidate_grid(spec,resolution,random_candidates,seed)
  X <- as.matrix(cand[,spec$components,drop=FALSE]); if(!nrow(X)) .mix_stop("No candidate mixture found.")
  ev <- eval_at(X); good <- which(ev$feasible); grid_n <- nrow(X); grid_good <- length(good)
  records <- restoration <- list(); eval_count <- grid_n
  if(method=="hybrid" && !length(good) && any(is.finite(ev$score$violation))) {
    rank <- which(is.finite(ev$score$violation)); rank <- rank[order(ev$score$violation[rank])]
    pool <- utils::head(rank,20L*n_starts); starts <- .mix_opt_anchors(X[pool,,drop=FALSE],n_starts); anchors <- .mix_opt_anchors(X)
    for(i in seq_len(nrow(starts))) {
      r <- .mix_opt_refine(starts[i,],restore,spec,anchors,numeric(),max_iter,line_points,opt_tol,crossings=crossing)
      restoration[[i]] <- r; eval_count <- eval_count+r$evaluations
      if(score(matrix(r$point,nrow=1L))$feasible[1L]) X <- rbind(X,r$point)
    }
    ev <- eval_at(X); good <- which(ev$feasible)
  }
  if(!length(good)) .mix_stop("No candidate satisfies all constraints; this is not proof of infeasibility.")
  ord <- good[order(ev$score$score[good],decreasing=TRUE)]
  initial <- ev$score$score[ord[1L]]; best <- X[ord[1L],]; bestscore <- initial
  if(method=="hybrid") {
    anchors <- .mix_opt_anchors(X); starts <- .mix_opt_anchors(X[utils::head(ord,20L*n_starts),,drop=FALSE],n_starts)
    for(i in seq_len(nrow(starts))) {
      r <- .mix_opt_refine(starts[i,],score,spec,anchors,numeric(),max_iter,line_points,opt_tol,crossings=crossing)
      records[[i]] <- r; eval_count <- eval_count+r$evaluations
      if(r$score>bestscore) {best <- r$point; bestscore <- r$score}
      if(is.finite(r$score)) X <- rbind(X,r$point)
    }
  }
  final <- eval_at(matrix(best,nrow=1L)); if(!final$feasible[1L]) .mix_stop("Final composition failed constraint verification.")
  X <- unique(rbind(X,best)); ev <- eval_at(X); good <- which(ev$feasible)
  DD <- as.data.frame(ev$D,check.names=FALSE); names(DD) <- paste0(".d_",resp)
  PP <- as.data.frame(ev$pass,check.names=FALSE); names(PP) <- paste0(".pass_",resp)
  tab <- cbind(ev$nd,as.data.frame(ev$Y,check.names=FALSE),DD,PP,overall_desirability=ev$overall,feasible=ev$feasible,
               .acceptable=ev$feasible & ev$overall>0,.cost=ev$cost,.budget_pass=ev$bp,.desirability_pass=ev$dp)
  targets <- vapply(settings,function(s) s$target %||% NA_real_,numeric(1))
  pi <- if(compute_pareto) good[.mix_pareto(ev$Y[good,,drop=FALSE],goals,targets)] else integer()
  if(final$overall[1L]==0 && objective=="desirability") .mix_warn("No positive global desirability found; returned composition is not desirable under the stated criteria.")
  out <- list(composition=stats::setNames(as.numeric(best),spec$components),prediction=final$Y[1L,],desirability=final$D[1L,],overall=final$overall[1L],
              candidate_results=tab,overlay=tab,pareto=tab[pi,c(spec$components,pn,resp),drop=FALSE],fits=fits,spec=spec,goals=goals,settings=settings,
              response_weights=rw,constraints=constraints,limits=limits,objective=objective,method=method,cost=final$cost[1L],costs=costs,amount=amount,budget=budget,
              min_desirability=min_desirability,response_tol=response_tol,opt_tol=opt_tol,process_values=process_values,offset_values=offset_values,acceptable=final$overall[1L]>0,
              search=list(initial_score=initial,final_score=bestscore,candidates=grid_n,feasible_candidates=grid_good,refinement_evaluations=eval_count-grid_n,
                          starts=records,restoration=restoration,global_certificate=FALSE,pareto_computed=compute_pareto))
  class(out) <- "mix_multiopt"; out
}

#' @export
print.mix_multi_fit <- function(x,...) {cat("<mix_multi_fit> Responses:",paste(x$responses,collapse=", "),"\n");invisible(x)}
#' @export
print.mix_multiopt <- function(x,...) {cat("<mix_multiopt>\nBest composition:\n");print(round(x$composition,6));cat("Responses:\n");print(round(x$prediction,6));cat("Overall desirability:",format(x$overall,digits=6)," Pareto points:",nrow(x$pareto),"\n");if(!is.null(x$cost) && is.finite(x$cost)) cat("Cost:",format(x$cost,digits=6),"\n");if(isFALSE(x$acceptable)) cat("Zero global desirability; not an acceptable compromise.\n");invisible(x)}
