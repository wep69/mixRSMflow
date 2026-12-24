# All objectives are maximized internally; infeasible responses never win.
.mix_opt_settings <- function(object, process_values, offset_value) {
  if (is.null(process_values)) process_values <- vapply(object$process, function(nm) stats::median(object$data[[nm]], na.rm=TRUE), numeric(1))
  if (!is.numeric(process_values) || length(process_values)!=length(object$process) ||
      anyDuplicated(names(process_values)) || !setequal(names(process_values),object$process) || any(!is.finite(process_values)))
    .mix_stop("Supply one finite named setting per process variable.")
  for (nm in object$process) {
    ran <- range(object$data[[nm]],na.rm=TRUE)
    if (process_values[[nm]] < ran[1] || process_values[[nm]] > ran[2]) .mix_stop("Process setting outside the observed range: ",nm)
  }
  if (!is.null(object$offset) && is.null(offset_value)) .mix_stop("Supply offset_value for optimization of an offset model.")
  if (!is.null(offset_value) && (!is.numeric(offset_value) || length(offset_value)!=1L || !is.finite(offset_value))) .mix_stop("Invalid offset_value.")
  list(process=process_values,offset=offset_value)
}

# Select a small geometrically diverse set of anchors deterministically.
.mix_opt_anchors <- function(X, n=8L) {
  X <- as.matrix(X); n <- min(n,nrow(X)); selected <- 1L
  distance <- rep(Inf,nrow(X))
  while (length(selected)<n) {
    distance <- pmin(distance,rowSums(sweep(X,2L,X[tail(selected,1L),],"-")^2))
    distance[selected] <- -Inf
    selected <- c(selected,which.max(distance))
  }
  X[selected,,drop=FALSE]
}

# Continuous feasible line search: sample a chord, bracket response-bound
# crossings, and refine feasible subintervals. This is a heuristic, not a
# certificate of global or even stationary optimality.
.mix_opt_refine <- function(x, score, spec, anchors, bounds, max_iter, line_points, opt_tol, crossings=NULL) {
  best <- score(matrix(x,nrow=1L)); history <- best$score[1L]
  n_eval <- 1L; status <- "iteration_limit"
  # Pairwise anchor differences give feasible directions even in a reduced affine hull.
  dif <- if(nrow(anchors)>1L) t(utils::combn(seq_len(nrow(anchors)),2L,function(i) anchors[i[2L],]-anchors[i[1L],])) else matrix(numeric(),0L,spec$q)
  for (it in seq_len(max_iter)) {
    before <- best$score[1L]
    directions <- rbind(sweep(anchors,2L,x,"-"),dif)
    norm <- sqrt(rowSums(directions^2)); directions <- directions[norm>spec$tol,,drop=FALSE]
    if(!nrow(directions)) {status <- "no_direction"; break}
    directions <- directions/sqrt(rowSums(directions^2))
    for (j in seq_len(nrow(directions))) {
      d <- directions[j,]; lim <- .mix_path_limits(x,d,spec)
      if(any(!is.finite(lim)) || lim[1]>0 || lim[2]<0 || diff(lim)<=spec$tol) next
      origin <- x
      evaluate <- function(t) {
        n_eval <<- n_eval+length(t)
        score(sweep(outer(t,d),2L,origin,"+"))
      }
      ts <- sort(unique(c(seq(lim[1],lim[2],length.out=line_points),0)))
      vals <- evaluate(ts)
      # Only sign-changing crossings are guaranteed to be bracketed. A narrow
      # feasible island between sampled points can be missed.
      roots <- numeric()
      cross_values <- if(is.null(crossings)) {
        bb <- bounds[is.finite(bounds)]
        outer(vals$prediction,bb,"-")
      } else as.matrix(crossings(vals))
      for (h in seq_len(ncol(cross_values))) {
        yy <- cross_values[,h]
        for (k in seq_len(length(ts)-1L)) {
          if (is.finite(yy[k]) && is.finite(yy[k+1L]) && sign(yy[k])*sign(yy[k+1L])<0) {
            root <- tryCatch(stats::uniroot(function(t) {
              v <- evaluate(t)
              if(is.null(crossings)) v$prediction[1L]-bb[h] else as.matrix(crossings(v))[1L,h]
            }, interval=ts[c(k,k+1L)],tol=min(opt_tol,1e-12))$root,error=function(e) NA_real_)
            if(is.finite(root)) roots <- c(roots,root)
          }
        }
      }
      ts <- sort(unique(c(ts,roots)))
      if(!is.null(crossings) && length(roots)) ts <- sort(unique(c(ts,(utils::head(ts,-1L)+utils::tail(ts,-1L))/2)))
      vals <- evaluate(ts)
      good <- which(is.finite(vals$score)); if(!length(good)) next
      k <- good[which.max(vals$score[good])]
      candidates <- ts[k]
      for (l in intersect(c(k-1L,k),seq_len(length(ts)-1L))) {
        a <- ts[l]; b <- ts[l+1L]
        if(b-a<=opt_tol || !is.finite(evaluate((a+b)/2)$score[1L])) next
        r <- stats::optimize(function(t) {
          v <- evaluate(t)$score[1L]; if(is.finite(v)) -v else .Machine$double.xmax/100
        },interval=c(a,b),tol=opt_tol)
        candidates <- c(candidates,r$minimum)
      }
      vals <- evaluate(candidates); k <- which.max(vals$score)
      if (length(k) && is.finite(vals$score[k]) && vals$score[k]>best$score[1L]) {
        x <- origin+candidates[k]*d; best <- vals[k,,drop=FALSE]
      }
    }
    history <- c(history,best$score[1L])
    if (best$score[1L]-before <= opt_tol*max(1,abs(before))) {status <- "no_material_improvement"; break}
  }
  list(point=x,score=best$score[1L],history=history,status=status,evaluations=n_eval)
}

#' Optimize a fitted mixture response surface under mixture constraints
#'
#' Grid and GA are finite/heuristic searches; hybrid adds continuous feasible
#' multi-start chord refinement. No global certificate is provided. Economic
#' optimization minimizes linear ingredient cost subject to fitted mean response
#' bounds, not a probability of specification compliance.
#' @param object A `mix_fit` object.
#' @param goal `maximize`, `minimize`, `target`, or `cost`.
#' @param target Target response for `goal="target"`.
#' @param method `hybrid`, `grid`, or `ga`.
#' @param grid_resolution Feasible-grid resolution.
#' @param random_candidates Number of random feasible candidates added to the grid.
#' @param near_tolerance Relative tolerance defining the near-optimal region.
#' @param seed Random seed; caller RNG state is restored.
#' @param process_values Fixed named numeric settings; default observed medians.
#' @param offset_value Fixed known offset for offset fits.
#' @param n_starts Number of distinct feasible starting candidates for hybrid refinement.
#' @param max_iter Maximum refinement sweeps per start or GA generations.
#' @param line_points Number of sampled points per chord (hybrid).
#' @param opt_tol Numerical refinement tolerance.
#' @param costs Named nonnegative cost per unit of each ingredient; required for cost goal.
#' @param amount Positive total quantity for cost calculation (default one mixture unit, or fixed amount for mix_fit_amount).
#' @param response_bounds Numeric lower and upper limits on fitted mean response.
#' @param response_tol Absolute numerical tolerance for response constraints.
#' @param level Confidence level for conditional mean interval at the selected point.
#' @return A `mix_optimum` object with composition, predicted response, optional cost,
#' search diagnostics and feasible near-optimal candidates.
#' @examples
#' sp <- mix_spec(c("A","B","C"))
#' d <- mix_demo_data("mixture",n_rep=2,seed=20)
#' fit <- mix_fit("response",d,sp)
#' mix_optimize(fit,method="grid",grid_resolution=7,random_candidates=0)
#' @export
mix_optimize <- function(object,goal=c("maximize","minimize","target","cost"),target=NULL,
                         method=c("hybrid","grid","ga"),grid_resolution=30L,
                         random_candidates=5000L,near_tolerance=0.01,seed=1L,
                         process_values=NULL,offset_value=NULL,n_starts=5L,max_iter=12L,
                         line_points=9L,opt_tol=1e-7,costs=NULL,amount=1,
                         response_bounds=c(-Inf,Inf),response_tol=1e-7,level=.95) {
  if(!inherits(object,"mix_fit")) .mix_stop("mix_optimize expects a mix_fit object.")
  goal<-match.arg(goal); method<-match.arg(method); spec<-object$spec
  scalar <- function(x) is.numeric(x) && length(x)==1L && is.finite(x)
  if(goal=="target" && !scalar(target)) .mix_stop("A finite scalar target is required.")
  if(!scalar(near_tolerance) || near_tolerance<0 || !scalar(opt_tol) || opt_tol<=0 || !scalar(response_tol) || response_tol<0 || !scalar(level) || level<=0 || level>=1 || !scalar(amount) || amount<=0) .mix_stop("Invalid optimization tolerance, level or amount.")
  if(!is.numeric(response_bounds) || length(response_bounds)!=2L || anyNA(response_bounds) || response_bounds[1]>response_bounds[2] || response_bounds[1]==Inf || response_bounds[2]==-Inf) .mix_stop("Invalid response_bounds.")
  if(goal=="cost" && is.null(costs)) .mix_stop("Named ingredient costs are required for the cost goal.")
  if(!is.null(costs)) {
    if(!is.numeric(costs) || anyDuplicated(names(costs)) || !setequal(names(costs),spec$components) || any(!is.finite(costs)) || any(costs<0)) .mix_stop("Costs must be finite, nonnegative and named for each component.")
    costs <- costs[spec$components]
  }
  n_starts <- .mix_count(n_starts,"n_starts",1L,100L); max_iter <- .mix_count(max_iter,"max_iter",1L,1000L)
  line_points <- .mix_count(line_points,"line_points",3L,1001L)
  seed <- .mix_count(seed,"seed",0L,.Machine$integer.max)
  settings <- .mix_opt_settings(object,process_values,offset_value)
  if(!is.null(costs) && !is.null(object$amount$column)) {
    dose <- settings$process[[object$amount$column]]
    if(missing(amount)) amount <- dose else if(abs(amount-dose)>spec$tol*max(1,abs(dose))) .mix_stop("Cost amount must match the fixed amount setting of mix_fit_amount.")
  }
  had_seed <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had_seed) old_seed <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had_seed) assign(".Random.seed",old_seed,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  set.seed(seed)
  make_data <- function(X) {
    d <- stats::setNames(as.data.frame(X,check.names=FALSE),spec$components)
    for(nm in object$process) d[[nm]] <- settings$process[[nm]]
    d
  }
  predict_at <- function(X, interval="none") mix_predict(object,make_data(X),interval=interval,level=level,new_offset=if(is.null(settings$offset)) NULL else rep(settings$offset,nrow(X)))
  score <- function(X) {
    X <- as.matrix(X); colnames(X) <- spec$components
    ok <- apply(X,1L,.mix_feasible,spec=spec); pr <- rep(NA_real_,nrow(X))
    if(any(ok)) pr[ok] <- predict_at(X[ok,,drop=FALSE])$.prediction
    co <- if(is.null(costs)) rep(NA_real_,nrow(X)) else drop(X%*%costs)*amount/spec$total
    obj <- switch(goal,maximize=pr,minimize=-pr,target=-abs(pr-target),cost=-co)
    feasible <- ok & is.finite(pr) & pr>=response_bounds[1]-response_tol & pr<=response_bounds[2]+response_tol & is.finite(obj)
    obj[!feasible] <- -Inf
    data.frame(prediction=pr,cost=co,score=obj,feasible=feasible)
  }
  cand <- .mix_candidate_grid(spec,grid_resolution,random_candidates,seed)
  X <- as.matrix(cand[,spec$components,drop=FALSE]); if(!nrow(X)) .mix_stop("No mixture candidate found; check region and candidate resolution.")
  ev <- score(X); good <- which(ev$feasible); grid_n <- nrow(X); grid_feasible <- length(good)
  restoration <- list(); eval_count <- grid_n
  if(!length(good) && method=="hybrid" && any(is.finite(ev$prediction))) {
    violation_score <- function(Z) {
      v <- score(Z); y <- v$prediction
      v$score <- -pmax(response_bounds[1]-y,y-response_bounds[2],0)
      v$score[!is.finite(v$score)] <- -Inf
      v
    }
    rank <- which(is.finite(ev$prediction)); rank <- rank[order(violation_score(X)$score[rank],decreasing=TRUE)]
    anchors <- .mix_opt_anchors(X); pool <- utils::head(rank,20L*n_starts)
    starts <- .mix_opt_anchors(X[pool,,drop=FALSE],n_starts)
    for(i in seq_len(nrow(starts))) {
      r <- .mix_opt_refine(starts[i,],violation_score,spec,anchors,response_bounds,max_iter,line_points,opt_tol)
      restoration[[i]] <- r; eval_count <- eval_count+r$evaluations
      if(score(matrix(r$point,nrow=1L))$feasible[1L]) X <- rbind(X,r$point)
    }
    ev <- score(X); good <- which(ev$feasible)
  }
  if(!length(good)) .mix_stop("No candidate satisfies the fitted response bounds; this is not proof of infeasibility. Increase candidate coverage or revise bounds.")
  ord <- good[order(ev$score[good],decreasing=TRUE)]; best <- X[ord[1L],]; bestscore <- ev$score[ord[1L]]
  initial_score <- bestscore; records <- list()
  if(method=="hybrid") {
    anchors <- .mix_opt_anchors(X)
    pool <- ord[seq_len(min(length(ord),max(n_starts,20L*n_starts)))]; starts <- .mix_opt_anchors(X[pool,,drop=FALSE],n_starts)
    for(i in seq_len(nrow(starts))) {
      r <- .mix_opt_refine(starts[i,],score,spec,anchors,response_bounds,max_iter,line_points,opt_tol)
      records[[i]] <- r; eval_count <- eval_count+r$evaluations
      if(r$score>bestscore) {best<-r$point;bestscore<-r$score}
    }
  } else if(method=="ga") {
    # Convex combinations preserve the geometric restrictions; response bounds
    # are checked explicitly. The current best is retained in every generation.
    pop <- X[ord[seq_len(min(80L,length(ord)))],,drop=FALSE]; hist <- bestscore
    for(g in seq_len(max_iter)) {
      a <- pop[sample.int(nrow(pop),80L,replace=TRUE),,drop=FALSE]
      b <- X[sample.int(nrow(X),80L,replace=TRUE),,drop=FALSE]; w <- stats::runif(80L)
      child <- a*w+b*(1-w); trial <- rbind(pop,child); v <- score(trial); eval_count <- eval_count+nrow(trial)
      keep <- which(v$feasible); keep <- keep[order(v$score[keep],decreasing=TRUE)]; keep <- utils::head(keep,80L)
      pop <- trial[keep,,drop=FALSE]
      if(v$score[keep[1L]]>bestscore) {best<-pop[1L,];bestscore<-v$score[keep[1L]]}
      hist <- c(hist,bestscore)
    }
    records[[1L]] <- list(history=hist,status="generation_limit")
  }
  bestmat <- matrix(best,nrow=1L,dimnames=list(NULL,spec$components)); final <- score(bestmat)
  if(!final$feasible[1L]) .mix_stop("Final optimum failed feasibility verification.")
  response <- predict_at(bestmat,"confidence")
  finite <- ev$score[good]; tol_abs <- near_tolerance*max(diff(range(finite)),abs(bestscore),1e-12)
  keep <- good[ev$score[good]>=bestscore-tol_abs]
  near <- make_data(rbind(X[keep,,drop=FALSE],bestmat)); near$.prediction <- c(ev$prediction[keep],final$prediction)
  if(!is.null(costs)) near$.cost <- c(ev$cost[keep],final$cost)
  near <- unique(near)
  comp <- stats::setNames(as.numeric(best),spec$components)
  out<-list(composition=comp,prediction=final$prediction[1L],lower=min(response$.lower,response$.upper),upper=max(response$.lower,response$.upper),
            goal=goal,target=target,method=method,near_tolerance=near_tolerance,near_optimal=near,
            fit=object,spec=spec,seed=seed,process_values=settings$process,offset_value=settings$offset,
            costs=costs,amount=amount,cost=final$cost[1L],response_bounds=response_bounds,response_tol=response_tol,level=level,
            search=list(initial_score=initial_score,final_score=bestscore,candidates=grid_n,feasible_candidates=grid_feasible,evaluations=eval_count,restoration=restoration,starts=records,global_certificate=FALSE),
            audit=list(.mix_audit("mix_optimize",list(goal=goal,method=method))))
  class(out)<-"mix_optimum";out
}

#' Quantify uncertainty in the location of the optimum
#'
#' @param object A `mix_optimum` or `mix_fit` object.
#' @param method `parametric` coefficient simulation or `residual_bootstrap`.
#' @param B Number of draws/bootstrap replicates.
#' @param level Confidence level.
#' @param grid_resolution Optimization grid used for each replicate.
#' @param seed Random seed.
#' @return A `mix_optimum_ci` object with marginal intervals and a joint cloud of optimal compositions.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 2, seed = 21)
#' fit <- mix_fit("response", d, sp)
#' ci <- mix_optimum_ci(fit, method = "parametric", B = 10, grid_resolution = 8, seed = 2)
#' ci$intervals
#' @export
mix_optimum_ci <- function(object,method=c("parametric","residual_bootstrap"),B=500L,level=0.95,
                           grid_resolution=20L,seed=1L) {
  method<-match.arg(method)
  opt0<-if(inherits(object,"mix_optimum"))object else mix_optimize(object,method="grid",grid_resolution=grid_resolution,seed=seed,random_candidates=0L)
  fit<-opt0$fit;if(!inherits(fit,"mix_fit")).mix_stop("A classical mix_fit is required.")
  if(opt0$goal=="cost" || any(is.finite(opt0$response_bounds %||% c(-Inf,Inf)))) .mix_stop("Optimum uncertainty for response-constrained or economic objectives is not implemented in this module.")
  if(!is.null(fit$offset) || !is.null(opt0$offset_value) || any(fit$weights!=1)) .mix_stop("Optimum uncertainty for offsets or weighted models is not implemented; use a supported model.")
  if(length(B)!=1L || !is.finite(B) || B<2 || B!=as.integer(B)) .mix_stop("B must be an integer >= 2.")
  if(fit$engine!="lm"&&method=="residual_bootstrap").mix_stop("Residual bootstrap is currently implemented for Gaussian linear mixture fits.")
  set.seed(seed);spec<-fit$spec;cand<-.mix_candidate_grid(spec,grid_resolution,1000L,seed+7L)
  if(length(fit$process))for(nm in fit$process)cand[[nm]]<-(opt0$process_values %||% vapply(fit$process,function(nm) stats::median(fit$data[[nm]],na.rm=TRUE),numeric(1)))[[nm]]
  Xc<-.mix_new_basis(fit,cand)
  cloud<-matrix(NA_real_,B,spec$q);resp<-rep(NA_real_,B)
  if(method=="parametric"){
    ee<-eigen((fit$vcov+t(fit$vcov))/2,symmetric=TRUE);vals<-pmax(ee$values,0)
    L<-ee$vectors%*%diag(sqrt(vals),length(vals))
    for(b in seq_len(B)){
      beta<-fit$coefficients+drop(L%*%rnorm(length(fit$coefficients)))
      eta<-drop(Xc%*%beta);pred<-if(fit$engine=="lm")eta else fit$family$linkinv(eta)
      j<-if(opt0$goal=="maximize")which.max(pred) else if(opt0$goal=="minimize")which.min(pred) else which.min(abs(pred-opt0$target))
      cloud[b,]<-as.numeric(cand[j,spec$components]);resp[b]<-pred[j]
    }
  } else {
    r<-fit$y-fit$fitted; r<-r-mean(r)
    for(b in seq_len(B)){
      db<-fit$data;db[[fit$response]]<-fit$fitted+sample(r,replace=TRUE)
      args<-c(list(response=fit$response,data=db,spec=spec,model=fit$model,family=fit$family,process=fit$process,process_order=fit$process_order,mixture_process=fit$mixture_process,terms=fit$active_terms),fit$basis_args)
      fb<-try(do.call(mix_fit,args),silent=TRUE);if(inherits(fb,"try-error"))next
      xb<-.mix_new_basis(fb,cand);pred<-drop(xb%*%fb$coefficients)
      j<-if(opt0$goal=="maximize")which.max(pred) else if(opt0$goal=="minimize")which.min(pred) else which.min(abs(pred-opt0$target))
      cloud[b,]<-as.numeric(cand[j,spec$components]);resp[b]<-pred[j]
    }
  }
  ok<-stats::complete.cases(cloud)&is.finite(resp);cloud<-cloud[ok,,drop=FALSE];resp<-resp[ok]
  if(nrow(cloud)<2L) .mix_stop("Fewer than two successful optimum replicates.")
  if(nrow(cloud)<max(2L,.2*B)).mix_warn("Few successful optimum replicates; inspect model stability.")
  colnames(cloud)<-spec$components;a<-(1-level)/2
  intervals<-data.frame(component=spec$components,estimate=opt0$composition,
                        lower=apply(cloud,2,stats::quantile,probs=a,na.rm=TRUE),
                        upper=apply(cloud,2,stats::quantile,probs=1-a,na.rm=TRUE),row.names=NULL)
  rint<-stats::quantile(resp,c(a,0.5,1-a),na.rm=TRUE)
  out<-list(optimum=opt0,method=method,B=B,successful=nrow(cloud),level=level,intervals=intervals,
            response_interval=stats::setNames(as.numeric(rint),c("lower","median","upper")),
            cloud=as.data.frame(cloud),seed=seed)
  class(out)<-"mix_optimum_ci";out
}

#' @export
print.mix_optimum <- function(x,...) {cat("<mix_optimum>",x$goal,"\nComposition:\n");print(round(x$composition,6));if(!is.null(x$cost) && is.finite(x$cost)) cat("Cost:",format(x$cost,digits=7),"\n");cat("Predicted response:",format(x$prediction,digits=7),"\nConditional model interval:",format(x$lower,digits=7),"to",format(x$upper,digits=7),"\nNear-optimal candidate points:",nrow(x$near_optimal),"\n");invisible(x)}
#' @export
print.mix_optimum_ci <- function(x,...) {cat("<mix_optimum_ci>",x$method," Successful:",x$successful,"/",x$B,"\n");print(x$intervals,row.names=FALSE);cat("Response interval:\n");print(x$response_interval);invisible(x)}
