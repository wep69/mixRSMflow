.mix_new_basis <- function(object, newdata) {
  args <- c(list(data=newdata, spec=object$spec, model=object$model,
                 process=object$process, process_order=object$process_order %||% 2L,
                 mixture_process=object$mixture_process %||% FALSE), object$basis_args)
  X <- do.call(mix_basis,args)
  required <- colnames(object$X)
  miss <- setdiff(required, colnames(X))
  if(length(miss)) .mix_stop("New-data basis is missing fitted terms: ", paste(miss, collapse = ", "))
  X[, required, drop=FALSE]
}

#' Predict from a fitted mixture model with uncertainty
#'
#' @param object A fitted mixture model.
#' @param newdata New mixture/process settings; defaults to fitted data.
#' @param interval `none`, `confidence`, or `prediction` (prediction is Gaussian only).
#' @param level Confidence level.
#' @param type `response` or `link` for GLMs.
#' @param new_offset Optional offset for new observations; required if the original offset was supplied as a vector and newdata is supplied.
#' @return Data frame with predictions and optional uncertainty limits.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 2, seed = 18)
#' fit <- mix_fit("response", d, sp)
#' head(mix_predict(fit, interval = "confidence"))
#' @export
mix_predict <- function(object,newdata=NULL,interval=c("none","confidence","prediction"),
                        level=0.95,type=c("response","link"),new_offset=NULL) {
  interval<-match.arg(interval); type<-match.arg(type)
  if (length(level)!=1L || !is.finite(level) || level<=0 || level>=1) .mix_stop("level must be between zero and one.")
  if(inherits(object,"mix_fit")) {
    nd<-newdata %||% object$data; X<- .mix_new_basis(object,nd)
    off <- new_offset
    if (is.null(off) && !is.null(object$offset)) {
      if (is.null(newdata)) off <- object$offset
      else if (!is.null(object$offset_name) && object$offset_name %in% names(nd)) off <- nd[[object$offset_name]]
      else .mix_stop("Supply new_offset for predictions from a model fitted with an offset.")
    }
    if (is.null(off)) off <- rep(0,nrow(X))
    if (!is.numeric(off) || length(off)!=nrow(X) || any(!is.finite(off))) .mix_stop("Invalid new_offset.")
    eta<-drop(X %*% object$coefficients)+off
    se_eta<-sqrt(pmax(0,rowSums((X %*% object$vcov)*X)))
    crit<-if(object$engine=="lm") stats::qt((1+level)/2,df=object$df_residual) else stats::qnorm((1+level)/2)
    if(object$engine=="lm" || type=="link") pred<-eta else pred<-object$family$linkinv(eta)
    out<-data.frame(.prediction=pred)
    if(interval!="none") {
      if(interval=="prediction" && any(object$weights != 1)) .mix_stop("Prediction intervals for weighted models require new-observation weights; not implemented.")
      if(interval=="prediction" && object$engine!="lm") .mix_stop("Prediction intervals are implemented only for Gaussian linear mixture models.")
      se_use<-if(interval=="prediction") sqrt(se_eta^2+object$dispersion) else se_eta
      lo_eta<-eta-crit*se_use; hi_eta<-eta+crit*se_use
      if(object$engine=="lm" || type=="link") {lo<-lo_eta;hi<-hi_eta} else {lo<-object$family$linkinv(lo_eta);hi<-object$family$linkinv(hi_eta)}
      out$.se_link<-se_eta; out$.lower<-lo; out$.upper<-hi
    }
    cbind(as.data.frame(nd,check.names=FALSE),out)
  } else if(inherits(object,"mix_fit_gls")) {
    nd <- newdata %||% object$data
    Xfull <- do.call(mix_basis, c(list(data=nd,spec=object$spec,model=object$model,process=object$process,mixture_process=object$mixture_process),object$basis_args))
    miss <- setdiff(object$basis_names, colnames(Xfull)); if(length(miss)) .mix_stop("New-data basis is missing fitted GLS terms.")
    X <- Xfull[,object$basis_names,drop=FALSE]
    beta <- stats::coef(object$fit); names(beta) <- object$basis_names
    eta <- drop(X %*% beta)
    out <- data.frame(.prediction=eta)
    if(interval!="none") {
      if(interval=="prediction") .mix_stop("Prediction intervals for correlated GLS observations are not provided because their variance depends on the specified new-observation correlation structure.")
      V <- stats::vcov(object$fit); rownames(V)<-colnames(V)<-object$basis_names
      se <- sqrt(pmax(0,rowSums((X %*% V)*X))); crit <- stats::qt((1+level)/2,df=object$fit$dims$N-object$fit$dims$p)
      out$.se_link<-se;out$.lower<-eta-crit*se;out$.upper<-eta+crit*se
    }
    cbind(nd,out)
  } else if(inherits(object,"mix_fit_mixed")) {
    nd<-newdata %||% object$data
    Xfull<-do.call(mix_basis,c(list(data=nd,spec=object$spec,model=object$model,process=object$process,mixture_process=object$mixture_process),object$basis_args))
    X<-Xfull[,object$basis_names,drop=FALSE]
    aug<-nd; for(j in seq_len(ncol(X))) aug[[object$safe_names[j]]]<-X[,j]
    pr<-stats::predict(object$fit,newdata=aug,re.form=NA,type=if(is.null(object$family))"response" else type)
    out <- data.frame(.prediction=as.numeric(pr))
    if (interval != "none") {
      if (interval == "prediction" || !is.null(object$family)) .mix_stop("Only approximate fixed-effect Gaussian confidence intervals are available for mixed models.")
      V <- as.matrix(stats::vcov(object$fit))[object$safe_names,object$safe_names,drop=FALSE]
      se <- sqrt(pmax(0,rowSums((X %*% V)*X)))
      crit <- stats::qnorm((1+level)/2)
      out$.se_link <- se; out$.lower <- pr-crit*se; out$.upper <- pr+crit*se
    }
    cbind(nd,out)
  } else if(inherits(object,"mix_fit_bayes")) {
    nd<-newdata %||% object$data
    Xfull<-do.call(mix_basis,c(list(data=nd,spec=object$spec,model=object$model,process=object$process,mixture_process=object$mixture_process),object$basis_args))
    X<-Xfull[,object$basis_names,drop=FALSE]
    aug<-nd; for(j in seq_len(ncol(X))) aug[[object$safe_names[j]]]<-X[,j]
    ep<-brms::posterior_epred(object$fit,newdata=aug,re_formula=NA)
    a<-(1-level)/2
    out<-data.frame(.prediction=colMeans(ep),.lower=apply(ep,2,stats::quantile,probs=a),.upper=apply(ep,2,stats::quantile,probs=1-a))
    cbind(nd,out)
  } else .mix_stop("Unsupported fitted object.")
}

#' @export
predict.mix_fit <- function(object,newdata=NULL,...) mix_predict(object,newdata=newdata,...)

.mix_path_limits <- function(reference,direction,spec,tol=1e-10) {
  lo<--Inf; hi<-Inf
  for(i in seq_along(reference)) {
    d<-direction[i]
    if(abs(d)<tol) next
    a<-(spec$lower[i]-reference[i])/d; b<-(spec$upper[i]-reference[i])/d
    lo<-max(lo,min(a,b)); hi<-min(hi,max(a,b))
  }
  if(nrow(spec$A)) {
    ar<-drop(spec$A%*%reference); ad<-drop(spec$A%*%direction)
    for(j in seq_along(ar)) {
      if(abs(ad[j])<tol) {if(ar[j]>spec$b[j]+spec$tol) return(c(NA,NA)); next}
      bound<-(spec$b[j]-ar[j])/ad[j]
      if(ad[j]>0) hi<-min(hi,bound) else lo<-max(lo,bound)
    }
  }
  # Curved regions are convex; intersect the line with their feasible interval.
  if (!all(is.finite(c(lo,hi))) || lo>hi) return(c(lo,hi))
  if (!identical(spec$region$type,"polytope")) {
    clip <- function(t) {
      if (.mix_feasible(reference+t*direction,spec)) return(t)
      a <- 0; b <- t
      for (k in seq_len(60L)) {m <- (a+b)/2; if (.mix_feasible(reference+m*direction,spec)) a <- m else b <- m}
      a
    }
    lo <- clip(lo); hi <- clip(hi)
  }
  c(lo,hi)
}

.mix_cox_direction <- function(reference,i,spec) {
  s<-reference/spec$total
  d<-numeric(spec$q); d[i]<-1
  if(s[i] >= 1-spec$tol) .mix_stop("Reference point is degenerate for this Cox direction.")
  others<-setdiff(seq_len(spec$q),i)
  d[others]<--s[others]/(1-s[i])
  d
}

.mix_piepel_direction <- function(reference,i,spec) {
  L<-spec$lower; scale<-spec$total-sum(L)
  if(scale<=spec$tol) .mix_stop("Lower bounds leave no L-pseudocomponent space.")
  z<-(reference-L)/scale
  d_z<-numeric(spec$q); d_z[i]<-1
  if(z[i]>=1-spec$tol) .mix_stop("Reference is degenerate in L-pseudocomponent space.")
  others<-setdiff(seq_len(spec$q),i); d_z[others]<--z[others]/(1-z[i])
  d_z
}

#' Compute interpretable component effects and trace paths
#'
#' @param object A `mix_fit` object.
#' @param type Effect type: `cox`, `piepel`, `component_trace`, `substitution`, or `directional`.
#' @param component Focal component name.
#' @param reference Reference composition; defaults to the fitted specification center.
#' @param n Number of trace points.
#' @param from_component Component to decrease for substitution effects.
#' @param to_component Component to increase for substitution effects.
#' @param direction Optional custom direction vector for `directional`.
#' @param delta Small step used to report a local numerical slope.
#' @param process_values Named numeric settings for all process variables; default fitted medians.
#' @param level Confidence level for pointwise predictions and link-scale contrasts.
#' @param offset_value Constant offset for the trace; required for offset models.
#' @return A `mix_effect` list with path, predictions, and local slope.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 2, seed = 17)
#' fit <- mix_fit("response", d, sp)
#' e <- mix_effects(fit, type = "cox", component = "A", n = 21)
#' head(e$path)
#' @export
mix_effects <- function(object,type=c("cox","piepel","component_trace","substitution","directional"),
                        component=NULL,reference=NULL,n=101L,from_component=NULL,to_component=NULL,
                        direction=NULL,delta=1e-4,process_values=NULL,level=0.95,offset_value=NULL) {
  if(!inherits(object,"mix_fit")) .mix_stop("mix_effects expects a mix_fit object.")
  type<-match.arg(type); spec<-object$spec; ref<-as.numeric(reference %||% spec$center)
  n <- .mix_count(n,"n",minimum=2L)
  if (length(delta)!=1L || !is.finite(delta) || delta<=0 || length(level)!=1L || !is.finite(level) || level<=0 || level>=1) .mix_stop("Invalid delta or level.")
  if (!is.null(names(reference))) {if(!setequal(names(reference),spec$components) || anyDuplicated(names(reference))) .mix_stop("Invalid reference names."); ref<-as.numeric(reference[spec$components])}
  if(!.mix_feasible(ref,spec)) .mix_stop("reference must be feasible.")
  if(type%in%c("cox","piepel","component_trace")) {
    if(is.null(component)||!component%in%spec$components) .mix_stop("A valid component is required.")
    i<-match(component,spec$components)
    d<-if(type=="piepel") .mix_piepel_direction(ref,i,spec) else .mix_cox_direction(ref,i,spec)
  } else if(type=="substitution") {
    if(is.null(from_component)||is.null(to_component)||!all(c(from_component,to_component)%in%spec$components)) .mix_stop("Valid from_component and to_component are required.")
    if (identical(from_component,to_component)) .mix_stop("Substitution components must be different.")
    d<-numeric(spec$q);d[match(from_component,spec$components)]<--1;d[match(to_component,spec$components)]<-1
  } else {
    if(is.null(direction)||length(direction)!=spec$q||any(!is.finite(direction))||abs(sum(direction))>1e-8) .mix_stop("direction must have q elements summing to zero.")
    d<-as.numeric(direction)
  }
  if (any(!is.finite(d)) || max(abs(d))<=spec$tol) .mix_stop("Direction must be finite and nonzero.")
  lim<-.mix_path_limits(ref,d,spec)
  if(any(!is.finite(lim)) || lim[1]>0 || lim[2]<0) .mix_stop("No valid trace interval through reference.")
  if (!is.null(object$offset) && is.null(offset_value)) .mix_stop("Supply offset_value for traces from offset models.")
  if (!is.null(offset_value) && (length(offset_value)!=1L || !is.finite(offset_value))) .mix_stop("Invalid offset_value.")
  if (is.null(process_values)) process_values <- vapply(object$process, function(nm) stats::median(object$data[[nm]]), numeric(1))
  if(length(object$process) && (!is.numeric(process_values) || !setequal(names(process_values),object$process) || anyDuplicated(names(process_values)) || any(!is.finite(process_values)))) .mix_stop("Supply one finite named setting per process variable.")
  make_data <- function(tt) {
    X<-as.data.frame(sweep(outer(tt,d),2,ref,"+"),check.names=FALSE); names(X)<-spec$components
    for(nm in object$process) X[[nm]]<-process_values[[nm]]
    X
  }
  pred_at <- function(tt, interval="none") mix_predict(object,make_data(tt),interval=interval,level=level,new_offset=if(is.null(offset_value)) NULL else rep(offset_value,length(tt)))
  tt<-sort(unique(c(seq(lim[1],lim[2],length.out=n),0)))
  ok<-vapply(tt,function(t) .mix_feasible(ref+t*d,spec),logical(1)); tt<-tt[ok]
  pred<-pred_at(tt,"confidence"); pred$.delta<-tt
  # Contrast covariance uses the SAME fitted covariance at both points.
  contrast_row <- function(a,b,div=1) {
    X<-.mix_new_basis(object,make_data(c(a,b))); (X[2,]-X[1,])/div
  }
  contrast_at <- function(a,b,div=1) {
    C<-contrast_row(a,b,div)
    est<-sum(C*object$coefficients); se<-sqrt(max(0,drop(t(C)%*%object$vcov%*%C)))
    crit<-if(object$engine=="lm") stats::qt((1+level)/2,object$df_residual) else stats::qnorm((1+level)/2)
    c(estimate=est,se=se,lower=est-crit*se,upper=est+crit*se)
  }
  eps<-min(delta,0.1*(lim[2]-lim[1])); slope<-NA_real_; scheme<-"none"; slope_C<-rep(NA_real_,ncol(object$X))
  ci<-c(estimate=NA_real_,se=NA_real_,lower=NA_real_,upper=NA_real_)
  if(eps>0) {
    a<-max(lim[1],-eps); b<-min(lim[2],eps)
    if(b>a) {scheme<-if(a<0 && b>0) "two-sided" else if(a==0) "forward" else "backward"
      pp<-pred_at(c(a,b))$.prediction; slope<-(pp[2]-pp[1])/(b-a); ci<-contrast_at(a,b,b-a); slope_C<-contrast_row(a,b,b-a)}
  }
  partial<-t(vapply(tt,function(t) contrast_at(0,t),numeric(4)))
  pred$.effect_link<-partial[,1]; pred$.effect_se<-partial[,2]; pred$.effect_lower<-partial[,3]; pred$.effect_upper<-partial[,4]
  pred$.effect_response<-pred$.prediction-pred$.prediction[match(0,tt)]
  out<-list(type=type,component=component,reference=stats::setNames(ref,spec$components),direction=stats::setNames(d,spec$components),limits=lim,path=pred,local_slope=slope,local_slope_link=ci,slope_contrast=stats::setNames(slope_C,colnames(object$X)),slope_scheme=scheme,total_effect_link=contrast_at(lim[1],lim[2]),total_effect_response=diff(pred_at(lim)$.prediction),effect_scale=if(object$engine=="lm") "response" else "link",process_values=process_values,level=level)
  class(out)<-"mix_effect";out
}

#' @export
print.mix_effect <- function(x,...) {
  cat("<mix_effect>",x$type,"\n")
  if(!is.null(x$component)) cat(" Component:",x$component,"\n")
  cat(" Local slope:",format(x$local_slope,digits=6),"\n")
  print(utils::head(x$path,8L),row.names=FALSE);invisible(x)
}
