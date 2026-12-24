# Internal worker: fixed per-replicate seeds also work with PSOCK workers.
.mix_boot_worker <- function(seed, X, y, w, off, fitted, residual_pool, sigma,
                             method, Xnew, offnew, goal, target, compositions) {
  if (!is.null(seed)) set.seed(seed)
  n <- length(y)
  tryCatch({
    ii <- if (method == "pairs") sample.int(n,n,replace=TRUE) else seq_len(n)
    yy <- switch(method,pairs=y[ii],residual=fitted+sample(residual_pool,n,replace=TRUE),
                 parametric=fitted+stats::rnorm(n,sd=sigma/sqrt(w)))
    f <- stats::lm.wfit(X[ii,,drop=FALSE], yy, w[ii], offset=off[ii])
    if(f$rank<ncol(X) || any(!is.finite(f$coefficients))) stop("Rank deficient refit")
    b <- f$coefficients
    pred <- drop(Xnew%*%b)+offnew
    ans <- c(b,pred)
    if(!is.null(goal)) {
      j <- switch(goal,maximize=which.max(pred),minimize=which.min(pred),target=which.min(abs(pred-target)))
      ans <- c(ans,compositions[j,],pred[j])
    }
    if(any(!is.finite(ans))) stop("Nonfinite bootstrap estimate")
    list(value=unname(ans),error=NA_character_)
  },error=function(e) list(value=NULL,error=conditionMessage(e)))
}

.mix_boot_dispatch <- function(seed,args) do.call(.mix_boot_worker,c(list(seed=seed),args))

.mix_boot_bca <- function(draws, estimate, jack, level) {
  B <- length(draws)
  z0 <- stats::qnorm(max(.5/B,min(1-.5/B,(sum(draws<estimate)+.5*sum(draws==estimate))/B)))
  d <- mean(jack)-jack; den <- 6*sum(d^2)^1.5
  if(!is.finite(den) || den<=0) return(c(NA_real_,NA_real_))
  acc <- sum(d^3)/den
  z <- stats::qnorm(c((1-level)/2,(1+level)/2)); v <- z0+z
  if(any(1-acc*v<=0)) return(c(NA_real_,NA_real_))
  probs <- stats::pnorm(z0+v/(1-acc*v))
  if(any(probs<1/(B+1) | probs>B/(B+1))) return(c(NA_real_,NA_real_))
  as.numeric(stats::quantile(draws,probs,names=FALSE))
}

#' Bootstrap coefficients, mean predictions and finite-grid optima
#'
#' Independent Gaussian linear observations only. Residual bootstrap assumes
#' homoscedasticity and uses centered leverage-adjusted residuals; parametric
#' bootstrap simulates Gaussian observations conditional on the design and known
#' relative precision weights. Pairs bootstrap assumes exchangeable independent
#' observations and may lose design rank. BCa uses delete-one jackknife and is
#' offered only for smooth coefficient/mean estimands under pairs resampling.
#' An optimum is selected from the supplied finite candidate set, not certified
#' as a continuous global optimum. Optimum intervals are marginal percentiles.
#' @param object A Gaussian `mix_fit` with positive residual degrees of freedom.
#' @param B Number of attempted bootstrap replicates, at least 2.
#' @param method `residual`, `parametric`, or `pairs`.
#' @param level Confidence level.
#' @param interval `percentile` or `bca` (pairs, without optimum only).
#' @param newdata Optional fixed prediction or optimization candidate data frame.
#' @param new_offset Known offsets at newdata, if required.
#' @param goal Optional `maximize`, `minimize`, or `target` for grid optimization.
#' @param target Target value if goal is `target`.
#' @param seed Integer seed. Caller RNG state is restored on exit.
#' @param workers Number of workers; PSOCK for multiple workers (installed package required).
#' @return List with estimates, intervals, successful draws, failures, prediction data and configuration.
#' @examples
#' sp <- mix_spec(c("A","B","C"))
#' d <- mix_demo_data("mixture", n_rep=3)
#' f <- mix_fit("response",d,sp)
#' b <- mix_bootstrap(f,B=20,seed=12)
#' b$intervals
#' @export
mix_bootstrap <- function(object,B=1000L,method=c("residual","parametric","pairs"),
                          level=.95,interval=c("percentile","bca"),newdata=NULL,
                          new_offset=NULL,goal=NULL,target=NULL,seed=1L,workers=1L) {
  method<-match.arg(method); interval<-match.arg(interval)
  integer_ok <- function(x,min=1) is.numeric(x)&&length(x)==1L&&is.finite(x)&&x>=min&&x<=.Machine$integer.max&&x==floor(x)
  if(!integer_ok(B,2)||!integer_ok(workers)||!integer_ok(seed,0)) .mix_stop("Invalid B, workers or seed.")
  if(length(level)!=1L||!is.finite(level)||level<=0||level>=1) .mix_stop("Invalid confidence level.")
  if(!inherits(object,"mix_fit")||object$engine!="lm"||object$df_residual<=0||
     !is.finite(object$dispersion)||object$dispersion<=0) .mix_stop("Bootstrap requires a nonsaturated Gaussian linear fit with positive residual variance.")
  if(method=="residual" && any(object$weights!=1)) .mix_stop("Residual bootstrap requires unit weights.")
  if(!is.null(goal)) {
    goal<-match.arg(goal,c("maximize","minimize","target"))
    if(is.null(newdata)||!nrow(newdata)) .mix_stop("Supply a nonempty candidate data frame for optimization.")
    if(goal=="target"&&(length(target)!=1L||!is.finite(target))) .mix_stop("A finite target is required.")
    if(any(!vapply(seq_len(nrow(newdata)),function(i) .mix_feasible(unlist(newdata[i,object$spec$components]),object$spec),logical(1)))) .mix_stop("All optimization candidates must be feasible.")
  }
  if(interval=="bca"&&(method!="pairs"||!is.null(goal))) .mix_stop("BCa is supported only for pairs coefficient/mean intervals without optimization.")
  X<-object$X; y<-object$y; w<-object$weights; n<-length(y); off<-object$offset %||% rep(0,n)
  Xnew<-matrix(numeric(),0L,ncol(X)); offnew<-numeric(); compositions<-NULL
  est<-unname(object$coefficients); labels<-colnames(X); kinds<-rep("coefficient",length(est))
  if(!is.null(newdata)) {
    newdata<-as.data.frame(newdata,check.names=FALSE)
    if(!nrow(newdata)) .mix_stop("newdata has no rows.")
    Xnew<-.mix_new_basis(object,newdata)
    pr<-mix_predict(object,newdata,new_offset=new_offset)$.prediction
    offnew<-pr-drop(Xnew%*%object$coefficients)
    est<-c(est,pr); labels<-c(labels,as.character(seq_len(nrow(Xnew)))); kinds<-c(kinds,rep("mean_prediction",length(pr)))
    if(!is.null(goal)) {
      compositions<-as.matrix(newdata[object$spec$components]); j<-switch(goal,maximize=which.max(pr),minimize=which.min(pr),target=which.min(abs(pr-target)))
      est<-c(est,compositions[j,],pr[j]); labels<-c(labels,object$spec$components,object$response)
      kinds<-c(kinds,rep("optimum_composition",ncol(compositions)),"optimum_response")
    }
  }
  pool<-numeric()
  if(method=="residual") {
    h<-mix_diagnose(object)$observations$leverage
    if(any(h>=1-1e-8)) .mix_stop("Residual bootstrap unavailable for leverage near one.")
    pool<-(y-object$fitted)/sqrt(1-h); pool<-pool-mean(pool)
  }
  had<-exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had) old<-get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  set.seed(seed); seeds<-sample.int(.Machine$integer.max,B,replace=FALSE)
  args<-list(X=X,y=y,w=w,off=off,fitted=object$fitted,residual_pool=pool,sigma=sqrt(object$dispersion),method=method,Xnew=Xnew,offnew=offnew,goal=goal,target=target,compositions=compositions)
  if(workers>1L) {
    cl<-parallel::makePSOCKcluster(min(workers,B)); on.exit(parallel::stopCluster(cl),add=TRUE)
    reps<-parallel::parLapply(cl,seeds,.mix_boot_dispatch,args=args)
  } else reps<-lapply(seeds,function(s) do.call(.mix_boot_worker,c(list(seed=s),args)))
  good<-vapply(reps,function(r) is.null(r$value)==FALSE,logical(1))
  if(sum(good)<2L) .mix_stop("Fewer than two successful bootstrap replicates.")
  if(mean(good)<.9) .mix_warn("More than 10% of bootstrap refits failed; inspect stability.")
  draws<-do.call(rbind,lapply(reps[good],function(r) r$value)); colnames(draws)<-paste(kinds,labels,sep=":")
  a<-(1-level)/2
  ci<-t(apply(draws,2,stats::quantile,probs=c(a,1-a),names=FALSE))
  status<-rep("ok",length(est))
  if(interval=="bca") {
    jack<-lapply(seq_len(n),function(i) {
      f<-stats::lm.wfit(X[-i,,drop=FALSE],y[-i],w[-i],offset=off[-i])
      if(f$rank<ncol(X)) return(rep(NA_real_,length(est)))
      c(f$coefficients,drop(Xnew%*%f$coefficients)+offnew)
    })
    jack<-do.call(rbind,jack)
    ci<-t(vapply(seq_along(est),function(j) if(any(!is.finite(jack[,j]))) c(NA_real_,NA_real_) else .mix_boot_bca(draws[,j],est[j],jack[,j],level),numeric(2)))
    status[!stats::complete.cases(ci)]<-"BCa undefined or insufficient tail resolution"
  }
  tab<-data.frame(estimand=kinds,term=labels,estimate=est,std_error=apply(draws,2,stats::sd),lower=ci[,1],upper=ci[,2],status=status,row.names=NULL)
  structure(list(intervals=tab,draws=draws,successful=sum(good),B=B,failures=data.frame(replicate=which(!good),error=vapply(reps[!good],function(r) r$error,character(1))),
       method=method,interval=interval,level=level,seed=seed,replicate_seeds=seeds,workers=workers,newdata=newdata,goal=goal,target=target,spec=object$spec,binary_fixed_offset=length(offnew)==0L||diff(range(offnew))<=object$spec$tol),class="mix_bootstrap")
}
