# Self-contained PSOCK worker; all responses share the same row draw or error vector.
.mix_joint_boot_refit <- function(seed, Xlist, Y, Fitted, Off, pool, root, method) {
  tryCatch({
    set.seed(seed); n <- nrow(Y); m <- ncol(Y)
    ii <- if(method == "pairs") sample.int(n,n,replace=TRUE) else seq_len(n)
    yy <- switch(method, pairs=Y[ii,,drop=FALSE],
                 residual=Fitted+pool[sample.int(n,n,replace=TRUE),,drop=FALSE],
                 parametric=Fitted+matrix(stats::rnorm(n*m),n,m)%*%root)
    b <- lapply(seq_len(m),function(j) {
      f <- stats::lm.fit(Xlist[[j]][ii,,drop=FALSE], yy[,j]-Off[ii,j])
      if(f$rank<ncol(Xlist[[j]]) || any(!is.finite(f$coefficients))) stop("Rank deficient joint refit")
      unname(f$coefficients)
    })
    list(beta=b,error=NA_character_)
  },error=function(e) list(beta=NULL,error=conditionMessage(e)))
}

#' Joint bootstrap and finite-support multiresponse reoptimization
#'
#' All fits must be independent-row Gaussian linear models with unit weights
#' and identical original data in identical row order. Residual and parametric
#' methods additionally require the same model matrix. Pairs resamples entire
#' rows. Residual resamples centered leverage-adjusted residual vectors;
#' parametric draws use the joint residual covariance E'E/(n-p). Model terms,
#' desirability settings, constraints, process settings and offsets are fixed.
#' Reoptimization is on the full original finite support (including previously
#' response-infeasible candidates), not a new continuous search. Intervals are
#' marginal percentiles conditional on successful refits and, for optimum
#' estimands, on finding a feasible candidate. No-feasible draws are reported.
#' @param object A result from [mix_multiopt()].
#' @param B Attempted bootstrap replicates (at least 2).
#' @param method `residual`, `parametric` or `pairs`.
#' @param level Confidence level strictly between zero and one.
#' @param seed Nonnegative integer seed; caller RNG state is restored.
#' @param workers Number of PSOCK workers (installed package required).
#' @return List of coefficient and fixed-mean draws, optimum draws, percentile
#' intervals, residual covariance, selection frequencies and replicate status.
#' @export
mix_multi_bootstrap <- function(object,B=1000L,method=c("residual","parametric","pairs"),
                                level=.95,seed=1L,workers=1L) {
  method <- match.arg(method)
  B <- .mix_count(B,"B",2L,100000L); seed <- .mix_count(seed,"seed",0L,.Machine$integer.max)
  workers <- .mix_count(workers,"workers",1L,100L)
  if(!is.numeric(level)||length(level)!=1L||!is.finite(level)||level<=0||level>=1) .mix_stop("Invalid confidence level.")
  if(!inherits(object,"mix_multiopt")) .mix_stop("Supply a mix_multiopt object.")
  fits <- object$fits; resp <- names(fits); m <- length(fits)
  if(m<2L || any(!vapply(fits,function(f) inherits(f,"mix_fit") && identical(f$engine,"lm") && f$df_residual>0 && all(f$weights==1),logical(1)))) .mix_stop("Joint bootstrap requires at least two nonsaturated Gaussian unit-weight linear fits.")
  if(!all(vapply(fits,function(f) identical(f$data,fits[[1L]]$data),logical(1)))) .mix_stop("Fits must use identical source data and row order.")
  X <- lapply(fits,function(f) f$X); n <- nrow(X[[1L]])
  same <- all(vapply(X,function(x) identical(x,X[[1L]]),logical(1)))
  if(method!="pairs" && !same) .mix_stop("Residual and parametric joint bootstrap require the same model matrix; use pairs for different bases.")
  Y <- do.call(cbind,lapply(fits,function(f) f$y)); Fitted <- do.call(cbind,lapply(fits,function(f) f$fitted))
  Off <- do.call(cbind,lapply(fits,function(f) f$offset %||% rep(0,n)))
  E <- Y-Fitted; pool <- root <- NULL; covariance <- NULL
  if(same) {
    covariance <- crossprod(E)/(n-ncol(X[[1L]])); dimnames(covariance) <- list(resp,resp)
  }
  if(method=="residual") {
    h <- rowSums(qr.Q(qr(X[[1L]]))^2)
    if(any(h>=1-1e-8)) .mix_stop("Residual bootstrap unavailable for leverage near one.")
    pool <- E/sqrt(1-h); pool <- sweep(pool,2L,colMeans(pool),"-")
  }
  if(method=="parametric") {
    eg <- eigen(covariance,symmetric=TRUE)
    if(any(eg$values < -1e-10*max(1,max(abs(eg$values))))) .mix_stop("Invalid joint residual covariance.")
    root <- diag(sqrt(pmax(eg$values,0)),nrow=m)%*%t(eg$vectors)
  }
  tab <- object$candidate_results; sp <- object$spec; comp <- sp$components
  pn <- unique(unlist(lapply(fits,function(f) f$process),use.names=FALSE))
  nd <- tab[,c(comp,pn),drop=FALSE]
  if(!nrow(nd) || !all(apply(as.matrix(nd[,comp,drop=FALSE]),1L,.mix_feasible,spec=sp))) .mix_stop("Invalid finite candidate support.")
  fixed <- as.data.frame(as.list(object$composition),check.names=FALSE)
  for(nm in pn) fixed[[nm]] <- object$process_values[[nm]]
  # Append the reference separately so fixed-location predictions never depend on tie-breaking.
  xx <- lapply(fits,function(f) .mix_new_basis(f,rbind(nd,fixed)))
  noff <- vapply(resp,function(nm) if(nm %in% names(object$offset_values)) object$offset_values[[nm]] else 0,numeric(1))
  k <- nrow(nd); costs <- tab$.cost
  rw <- object$response_weights[resp]; limits <- object$limits[resp,,drop=FALSE]
  # These tolerances are saved by 08A; older objects used defaults unless supplied otherwise.
  rt <- object$response_tol %||% 1e-7; ot <- object$opt_tol %||% 1e-7
  if(is.null(object$response_tol)||is.null(object$opt_tol)) .mix_warn("Older optimization object: default constraint tolerances assumed; recreate it if nondefault tolerances were used.")
  evaluate <- function(beta) {
    pred <- vapply(seq_len(m),function(j) drop(xx[[j]]%*%beta[[j]])+noff[j],numeric(k+1L))
    if(any(!is.finite(pred))) stop("Nonfinite joint predictions")
    D <- vapply(seq_len(m),function(j) {
      s <- object$settings[[resp[j]]]
      .mix_desirability(pred[,j],object$goals[[resp[j]]],s$low,s$high,s$target,s$weight %||% 1,
                         s$weight_low %||% (s$weight %||% 1),s$weight_high %||% (s$weight %||% 1))
    },numeric(k+1L))
    overall <- .mix_multi_geomean(D,rw)
    pass <- rowSums(sweep(pred[seq_len(k),,drop=FALSE],2L,limits[,1L]-rt,">=") &
                    sweep(pred[seq_len(k),,drop=FALSE],2L,limits[,2L]+rt,"<="))==m
    if(!is.null(object$budget)) pass <- pass & costs<=object$budget+ot
    if(!is.null(object$min_desirability)) pass <- pass & overall[seq_len(k)]>=object$min_desirability-ot
    ids <- which(pass & is.finite(overall[seq_len(k)]))
    score <- if(object$objective=="cost") -costs else overall[seq_len(k)]
    ids <- ids[is.finite(score[ids])]; j <- if(length(ids)) ids[which.max(score[ids])] else NA_integer_
    ties <- if(length(ids)) sum(score[ids]==score[j]) else 0L
    list(fixed=c(pred[k+1L,],overall[k+1L]),j=j,ties=ties,
         optimum=if(is.na(j)) rep(NA_real_,length(comp)+m+2L) else c(as.numeric(unlist(nd[j,comp,drop=FALSE])),pred[j,],overall[j],costs[j]))
  }
  had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had) old <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  set.seed(seed); seeds <- sample.int(.Machine$integer.max,B,replace=FALSE)
  if(workers>1L) {
    cl <- parallel::makePSOCKcluster(min(workers,B)); on.exit(parallel::stopCluster(cl),add=TRUE)
    reps <- parallel::parLapply(cl,seeds,.mix_joint_boot_refit,Xlist=X,Y=Y,Fitted=Fitted,Off=Off,pool=pool,root=root,method=method)
  } else reps <- lapply(seeds,.mix_joint_boot_refit,Xlist=X,Y=Y,Fitted=Fitted,Off=Off,pool=pool,root=root,method=method)
  labels <- unlist(lapply(seq_len(m),function(j) paste(resp[j],colnames(X[[j]]),sep=":")),use.names=FALSE)
  coefdraw <- matrix(NA_real_,B,length(labels),dimnames=list(NULL,labels))
  fixed_draw <- matrix(NA_real_,B,m+1L,dimnames=list(NULL,c(resp,"overall_desirability")))
  optdraw <- matrix(NA_real_,B,length(comp)+m+2L,dimnames=list(NULL,c(comp,resp,"overall_desirability",".cost")))
  status <- rep("refit_failed",B); errors <- rep(NA_character_,B); selected <- rep(NA_integer_,B); ties <- integer(B)
  for(i in seq_len(B)) {
    r <- reps[[i]]; if(is.null(r$beta)) {errors[i] <- r$error; next}
    ev <- tryCatch(evaluate(r$beta),error=function(e) e)
    if(inherits(ev,"error")) {status[i] <- "evaluation_failed"; errors[i] <- conditionMessage(ev); next}
    coefdraw[i,] <- unlist(r$beta,use.names=FALSE); fixed_draw[i,] <- ev$fixed; optdraw[i,] <- ev$optimum
    selected[i] <- ev$j; ties[i] <- ev$ties; status[i] <- if(is.na(ev$j)) "no_feasible_candidate" else "ok"
  }
  refits <- status %in% c("ok","no_feasible_candidate"); ok <- status=="ok"
  if(sum(refits)<2L) .mix_warn("Fewer than two evaluated joint refits; intervals unavailable.")
  if(mean(ok)<.9) .mix_warn("Fewer than 90% of attempts produced feasible optima; inspect status and conditional intervals.")
  a <- (1-level)/2
  summarize <- function(mat,est,kind) {
    vals <- t(vapply(seq_len(ncol(mat)),function(j) {
      z <- mat[,j]; z <- z[is.finite(z)]
      if(length(z)<2L) return(c(length(z),NA_real_,NA_real_,NA_real_))
      c(length(z),stats::sd(z),stats::quantile(z,c(a,1-a),names=FALSE))
    },numeric(4)))
    data.frame(estimand=kind,term=colnames(mat),estimate=as.numeric(est),n=vals[,1],std_error=vals[,2],lower=vals[,3],upper=vals[,4],row.names=NULL)
  }
  b0 <- lapply(fits,function(f) f$coefficients); e0 <- evaluate(b0)
  intervals <- rbind(summarize(coefdraw,unlist(b0,use.names=FALSE),"coefficient"),
                     summarize(fixed_draw,e0$fixed,"fixed_mean"),summarize(optdraw,e0$optimum,"finite_optimum"))
  count <- tabulate(selected[ok],nbins=k)
  selection <- data.frame(candidate_id=seq_len(k),count=count,frequency_attempted=count/B,
                          frequency_conditional=if(sum(ok)) count/sum(ok) else rep(NA_real_,k))
  structure(list(intervals=intervals,coefficient_draws=coefdraw,fixed_draws=fixed_draw,optimum_draws=optdraw,
                 status=data.frame(replicate=seq_len(B),status=status,error=errors,candidate_id=selected,ties=ties),
                 selection=selection,candidates=nd,successful=sum(refits),feasible=sum(ok),B=B,
                 feasibility_given_refit=if(sum(refits)) sum(ok)/sum(refits) else NA_real_,
                 residual_covariance=covariance,reference_candidate=e0$j,method=method,level=level,seed=seed,
                 replicate_seeds=seeds,workers=workers,spec=sp,global_certificate=FALSE),class="mix_multi_bootstrap")
}
