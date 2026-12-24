# A line in the original composition coordinates, never a renormalized slice.
.mix_binary_path <- function(spec, resolution=101L, component=NULL) {
  n <- .mix_count(resolution,"resolution",2L,10001L)
  cc <- spec$components
  if(!identical(spec$region$type,"polytope")) .mix_stop("Binary graphics currently require a polytope region.")
  V <- as.matrix(mix_vertices(spec)[cc])
  if(!nrow(V)) .mix_stop("No feasible composition vertices.")
  span <- apply(V,2,function(z) diff(range(z)))
  varying <- cc[span>spec$tol]
  if(is.null(component)) component <- if(length(varying)) varying[1L] else cc[1L]
  if(!is.character(component)||length(component)!=1L||is.na(component)||!component%in%cc) .mix_stop("Unknown focal component.")
  if(length(varying) && !component%in%varying) .mix_stop("The focal component must vary on the feasible segment.")
  a <- V[which.min(V[,component]),]; b <- V[which.max(V[,component]),]
  if(length(varying)) {
    t <- (V[,component]-a[component])/(b[component]-a[component])
    if(max(abs(V-(outer(1-t,a)+outer(t,b))))>spec$tol*4) .mix_stop("Binary graphics require a one-dimensional feasible composition region.")
    w <- seq(0,1,length.out=n)
  } else w <- 0
  X <- as.data.frame(outer(1-w,a)+outer(w,b)); names(X)<-cc
  if(!all(apply(as.matrix(X),1,.mix_feasible,spec=spec))) .mix_stop("Infeasible binary path nodes.")
  other <- if(length(varying)==2L) setdiff(varying,component) else NULL
  list(compositions=X,component=component,other=other,free_total=if(length(other)) unname(a[component]+a[other]) else NULL,
       endpoints=rbind(a,b),fraction=w,dimension=as.integer(length(varying)>0L),spec=spec)
}

#' Evaluate a feasible one-dimensional mixture path
#' @param object A classical or generalized `mix_fit` or `mix_design`.
#' @param resolution Number of equally spaced path points (2 to 10001); a singleton returns one.
#' @param component Focal varying component; defaults to the first varying component.
#' @param interval Prediction interval type: none, confidence or prediction.
#' @param level Pointwise confidence level.
#' @param process_values Fixed named process settings; defaults to observed medians.
#' @param offset_value Known constant offset required for offset fits.
#' @param contrast none, additive (departure from feasible endpoint chord), or reference (difference from a reference composition).
#' @param reference Focal component value for reference contrast, in original units; defaults to the midpoint.
#' @return List with original compositions, plotting data, observed rows, path geometry and settings.
#' @details Linear constraints must define a segment or singleton. Confidence and prediction intervals use mix_predict; prediction intervals require unweighted Gaussian independent observations. Contrasts use the full fitted coefficient covariance and require Gaussian identity models; intervals are pointwise. Endpoint additivity refers to feasible anchors, not necessarily pure ingredients. Process and offset are fixed when predicting; only matching observed rows are overlaid. Residuals retain all original observations. SE and variance are on the linear predictor scale.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' mix_binary_data(f, resolution = 21, interval = "confidence")$grid
#' @export
mix_binary_data <- function(object,resolution=101L,component=NULL,interval=c("none","confidence","prediction"),level=.95,
    process_values=NULL,offset_value=NULL,contrast=c("none","additive","reference"),reference=NULL) {
  interval <- match.arg(interval); contrast <- match.arg(contrast)
  if(!inherits(object,"mix_fit")&&!inherits(object,"mix_design")) .mix_stop("Requires a mix_fit or mix_design object.")
  if(length(level)!=1L||!is.numeric(level)||!is.finite(level)||level<=0||level>=1) .mix_stop("Invalid confidence level.")
  path <- .mix_binary_path(object$spec,resolution,component); cc <- path$component; sp<-object$spec
  nd <- path$compositions; d <- data.frame(.x=nd[[cc]])
  obs <- data.frame(.x=object$data[[cc]],.row=seq_len(nrow(object$data)))
  if(inherits(object,"mix_design")) {
    if(interval!="none"||contrast!="none") .mix_stop("Designs have no fitted response or contrasts.")
    return(c(path,list(grid=d,observed=obs,settings=NULL,level=level)))
  }
  settings <- .mix_opt_settings(object,process_values,offset_value)
  if(is.null(object$offset)&&!is.null(offset_value)) .mix_stop("offset_value requires a fitted offset.")
  keep <- rep(TRUE,nrow(obs))
  for(nm in names(settings$process)) {
    nd[[nm]] <- settings$process[[nm]]
    keep <- keep & abs(object$data[[nm]]-settings$process[[nm]])<=sp$tol
  }
  if(!is.null(settings$offset)) keep <- keep & abs(object$offset-settings$offset)<=sp$tol
  obs$.response <- object$y; obs$.residual <- stats::residuals(object,type="response"); obs$.matching <- keep
  off <- if(is.null(settings$offset)) NULL else rep(settings$offset,nrow(nd))
  pr <- mix_predict(object,nd,interval=interval,level=level,new_offset=off)
  # Prediction columns are appended by mix_predict; use positions to avoid collisions with component names.
  pred <- pr[,seq.int(ncol(nd)+1L,ncol(pr)),drop=FALSE]
  d$.prediction <- pred$.prediction
  if(interval!="none") {
    d$.lower <- pred$.lower; d$.upper <- pred$.upper; d$.se <- pred$.se_link; d$.variance <- d$.se^2
  }
  if(contrast!="none") {
    if(object$engine!="lm"||object$df_residual<=0||any(!is.finite(object$vcov))) .mix_stop("Contrasts require a Gaussian identity fit with estimable covariance.")
    X <- .mix_new_basis(object,nd)
    if(contrast=="additive") {
      C <- X-outer(1-path$fraction,X[1L,])-outer(path$fraction,X[nrow(X),])
      d$.baseline <- (1-path$fraction)*d$.prediction[1L]+path$fraction*d$.prediction[nrow(d)]
    } else {
      r <- reference %||% mean(range(d$.x)); lim <- range(d$.x)
      if(!is.numeric(r)||length(r)!=1L||!is.finite(r)||r<lim[1]||r>lim[2]) .mix_stop("Reference outside the feasible segment.")
      w <- if(path$dimension) (r-lim[1])/diff(lim) else 0
      ref <- nd[1L,,drop=FALSE]; ref[sp$components] <- as.list((1-w)*path$endpoints[1,]+w*path$endpoints[2,])
      C <- sweep(X,2,drop(.mix_new_basis(object,ref)),"-")
      path$reference <- r
    }
    d$.effect <- drop(C%*%object$coefficients)
    d$.effect_se <- sqrt(pmax(0,rowSums((C%*%object$vcov)*C)))
    crit <- stats::qt((1+level)/2,object$df_residual)
    d$.effect_lower <- d$.effect-crit*d$.effect_se; d$.effect_upper <- d$.effect+crit*d$.effect_se
  }
  if(any(!is.finite(as.matrix(d)))) .mix_stop("Nonfinite path estimates or interval limits; check fitted model and residual degrees of freedom.")
  c(path,list(grid=d,newdata=nd,observed=obs,settings=settings,level=level,interval=interval,contrast=contrast,response=object$response))
}

.mix_binary_auto <- function(spec) {
  if(is.null(spec)||!identical(spec$region$type,"polytope")) return(FALSE)
  if(spec$q==2L||sum(spec$upper-spec$lower>spec$tol)<=2L||
     abs(sum(spec$lower)-spec$total)<=spec$tol||abs(sum(spec$upper)-spec$total)<=spec$tol) return(TRUE)
  # Do not turn default plotting into an expensive high-dimensional enumeration.
  if(!nrow(spec$A)||choose(2*spec$q+nrow(spec$A),spec$q-1L)>10000) return(FALSE)
  !inherits(try(.mix_binary_path(spec,2L),silent=TRUE),"try-error")
}

.mix_binary_plot <- function(object,type,resolution,extra,language) {
  tr <- function(en,pt) if(language=="pt") pt else en
  iscomparison <- type=="binary_comparison"
  fits <- if(iscomparison) object else list(object)
  if(iscomparison) {
    if(!is.list(fits)||length(fits)<2L||length(fits)>8L||!all(vapply(fits,inherits,logical(1),"mix_fit"))) .mix_stop("Supply a list of two to eight fitted models.")
    f <- fits[[1L]]
    if(!all(vapply(fits,function(g) identical(g$spec,f$spec)&&identical(g$data,f$data)&&identical(g$response,f$response)&&identical(g$process,f$process)&&identical(g$offset,f$offset)&&identical(g$weights,f$weights)&&identical(g$family$family,f$family$family)&&identical(g$family$link,f$family$link),logical(1)))) .mix_stop("Comparison requires common data, specification, response, process variables, weights, offsets and family/link.")
    if(is.null(names(fits))) names(fits)<-paste0(seq_along(fits),": ",vapply(fits,function(g) g$model,character(1)))
    .mix_check_names(names(fits),"model labels")
  }
  if(type=="binary_design"&&!inherits(object,"mix_design")&&!inherits(object,"mix_fit")) .mix_stop("Binary design requires a design or fit.")
  if(type!="binary_design"&&!all(vapply(fits,inherits,logical(1),"mix_fit"))) .mix_stop("This binary plot requires fitted models.")
  interval <- if(type=="binary_prediction") "prediction" else if(type%in%c("binary_confidence","binary_mean_se","binary_variance")) "confidence" else "none"
  contrast <- if(type=="binary_blending") "additive" else if(type=="binary_effect") "reference" else "none"
  # A design plot does not need a fit prediction (e.g. an offset model).
  if(type=="binary_design"&&inherits(object,"mix_fit")) {
    design <- list(spec=object$spec,data=object$data); class(design)<-"mix_design"; fits<-list(design)
  }
  if(type=="binary_residuals") {
    a <- .mix_binary_path(object$spec,resolution,extra$component)
    a$grid <- data.frame(.x=a$compositions[[a$component]])
    a$observed <- data.frame(.x=object$data[[a$component]],.residual=stats::residuals(object,type="response"))
    z <- list(a)
  } else z <- lapply(fits,function(f) mix_binary_data(f,resolution=resolution,component=extra$component,interval=interval,
    level=extra$level %||% .95,process_values=extra$process_values,offset_value=extra$offset_value,contrast=contrast,reference=extra$reference))
  a <- z[[1L]]; d<-a$grid; obs<-a$observed; cap<-NULL; sub<-NULL
  p <- ggplot2::ggplot()
  if(type=="binary_design") {
    p <- p+ggplot2::geom_segment(data=data.frame(.lo=min(d$.x),.hi=max(d$.x)),ggplot2::aes(x=.data$.lo,xend=.data$.hi,y=0,yend=0),colour="grey40")+
      ggplot2::geom_count(data=obs,ggplot2::aes(.data$.x,y=0),colour="#0072B2")+ggplot2::labs(size=tr("Runs","Ensaios"),y=NULL)+
      ggplot2::scale_y_continuous(breaks=NULL)+ggplot2::theme(panel.grid.major.y=ggplot2::element_blank())
  } else if(type=="binary_residuals") {
    p<-p+ggplot2::geom_hline(yintercept=0,linetype=2)+ggplot2::geom_point(data=obs,ggplot2::aes(.data$.x,.data$.residual),alpha=.7,colour="#0072B2")+ggplot2::labs(y=tr("Response residual","Res\u00edduo na escala da resposta"))
    cap<-tr("All observed rows, including all process/offset settings.","Todas as observa\u00e7\u00f5es, incluindo todos os n\u00edveis de processo e offset.")
  } else if(iscomparison) {
    dd<-do.call(rbind,lapply(seq_along(z),function(i) {q<-z[[i]]$grid; q$.model<-names(fits)[i];q}))
    dd$.model<-factor(dd$.model,levels=names(fits))
    p<-p+ggplot2::geom_point(data=dd,ggplot2::aes(.data$.x,.data$.prediction,colour=.data$.model),size=.7)+
      ggplot2::geom_line(data=dd,ggplot2::aes(.data$.x,.data$.prediction,colour=.data$.model,linetype=.data$.model),linewidth=.8)+
      ggplot2::scale_colour_manual(values=stats::setNames(mix_graphics_palette(length(fits)),names(fits)))+ggplot2::scale_linetype_manual(values=stats::setNames(rep(c("solid","dashed","dotted","dotdash","longdash","twodash"),length.out=length(fits)),names(fits)))+ggplot2::labs(colour=tr("Model","Modelo"),linetype=tr("Model","Modelo"),y=a$response)
  } else {
    val <- switch(type,binary_mean_se=".se",binary_variance=".variance",binary_blending=".effect",binary_effect=".effect",".prediction")
    ylab <- switch(type,binary_mean_se=tr("Mean SE (linear predictor scale)","EP da m\u00e9dia (escala do preditor linear)"),binary_variance=tr("Mean variance (linear predictor scale)","Vari\u00e2ncia da m\u00e9dia (escala do preditor linear)"),binary_blending=tr("Departure from feasible endpoint chord","Desvio da reta entre extremos vi\u00e1veis"),binary_effect=tr("Difference from reference","Diferen\u00e7a em rela\u00e7\u00e3o \u00e0 refer\u00eancia"),a$response)
    band <- if(contrast!="none") c(".effect_lower",".effect_upper") else if(type%in%c("binary_confidence","binary_prediction")) c(".lower",".upper") else NULL
    if(length(band)) {
      if(nrow(d)>1L) p<-p+ggplot2::geom_ribbon(data=d,ggplot2::aes(x=.data$.x,ymin=.data[[band[1]]],ymax=.data[[band[2]]]),fill="#0072B2",alpha=.17)
      else p<-p+ggplot2::geom_linerange(data=d,ggplot2::aes(x=.data$.x,ymin=.data[[band[1]]],ymax=.data[[band[2]]]),colour="#0072B2")
      cap<-paste0(round(100*a$level,2),"% ",if(type=="binary_prediction") tr("pointwise prediction intervals (new observation).","intervalos pontuais de predi\u00e7\u00e3o (nova observa\u00e7\u00e3o).") else tr("pointwise confidence intervals.","intervalos pontuais de confian\u00e7a."))
    }
    if(contrast!="none") p<-p+ggplot2::geom_hline(yintercept=0,linetype=2)
    if(type=="binary_effect") p<-p+ggplot2::geom_vline(xintercept=a$reference,linetype=3)
    if(type=="binary_blending") cap<-paste(cap,tr("Positive/negative departure is not necessarily beneficial/harmful; anchors may not be pure.","Desvio positivo/negativo n\u00e3o implica benef\u00edcio/preju\u00edzo; os extremos podem n\u00e3o ser puros."))
    if(nrow(d)>1L) p<-p+ggplot2::geom_line(data=d,ggplot2::aes(.data$.x,.data[[val]]),colour="#0072B2",linewidth=.85)
    else p<-p+ggplot2::geom_point(data=d,ggplot2::aes(.data$.x,.data[[val]]),colour="#0072B2")
    p<-p+ggplot2::labs(y=ylab)
  }
  if(type%in%c("binary_response","binary_confidence","binary_prediction","binary_comparison")&&isTRUE(extra$show_design %||% TRUE)) {
    p<-p+ggplot2::geom_point(data=obs[obs$.matching,,drop=FALSE],ggplot2::aes(.data$.x,.data$.response),shape=21,fill="white",colour="grey25",alpha=.8)
    cap<-paste(c(cap,tr("Observed points at matching settings only.","Pontos observados apenas nos n\u00edveis correspondentes.")),collapse=" ")
  }
  if(!is.null(a$settings)&&type!="binary_residuals") sub<-paste(c(if(length(a$settings$process)) paste(names(a$settings$process),signif(a$settings$process,5),sep="="),if(!is.null(a$settings$offset)) paste0("offset=",signif(a$settings$offset,5))),collapse="; ")
  unit <- if(a$spec$total==100&&identical(a$spec$units,"proportion")) "%" else if(language=="pt"&&identical(a$spec$units,"proportion")) "propor\u00e7\u00e3o" else a$spec$units
  axis_label<-function(nm) paste0(nm," (",unit,")")
  lim<-range(d$.x); sec<-ggplot2::waiver()
  if(length(a$other)&&!identical(extra$secondary_axis,FALSE)) {total_free<-a$free_total;sec<-ggplot2::sec_axis(~total_free-.,name=axis_label(a$other))}
  p+mix_graphics_theme()+ggplot2::scale_x_continuous(name=axis_label(a$component),sec.axis=sec,breaks=if(diff(lim)>0) ggplot2::waiver() else lim)+
    ggplot2::coord_cartesian(xlim=if(diff(lim)>0) lim else NULL)+ggplot2::labs(subtitle=if(length(sub)&&nzchar(sub)) sub else NULL,caption=cap)
}
