#' Evaluate a binary mixture-process or mixture-amount grid
#' @param object A mix_fit or a mix_multiopt with stored response models and settings.
#' @param process Name of the numeric process variable to vary; defaults to the sole variable (or amount column for amount fits).
#' @param resolution Composition grid size, from 2 to 301.
#' @param process_resolution Process grid size, from 2 to 301.
#' @param component Focal varying component in original units.
#' @param process_range Optional two increasing endpoints within the common observed process range.
#' @param process_levels Optional strictly increasing numeric levels within process_range; replaces the regular process grid.
#' @param process_values Named fixed settings for all other process variables. Defaults to observed medians or stored optimization settings.
#' @param offset_value Fixed offset for a single response fit, if required.
#' @param quantity response, mean_se, prediction_variance, desirability or overlay.
#' @param level Pointwise confidence level for uncertainty calculations.
#' @return List of grid data, original newdata, composition path, process settings, and multiresponse predictions and pass indicators when applicable.
#' @details Only nondegenerate one-dimensional polytope composition regions and numeric process variables are supported. The Cartesian grid lies within marginal observed process ranges; not necessarily within joint observed design support. No joint composition-process constraints are represented. Multiresponse plots use stored limits, costs, weights, offsets and budget; when the varied variable is a mixture amount, ingredient cost uses that amount. Overlay is nominal, not a predictive probability. Uncertainty is on the linear predictor scale and does not include residual variation.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- expand.grid(A = seq(0, 1, length.out = 5), amount = c(1, 2, 3), rep = 1:2)
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B + amount*(A + 2*B)) +
#'   ifelse(d$rep == 1, -.1, .1)
#' f <- mix_fit("y", d, sp, process = "amount", mixture_process = TRUE)
#' mix_binary_process_data(f, process = "amount", resolution = 11,
#'   process_resolution = 5)$grid
#' @export
mix_binary_process_data <- function(object,process=NULL,resolution=51L,process_resolution=31L,
    component=NULL,process_range=NULL,process_levels=NULL,process_values=NULL,offset_value=NULL,
    quantity=c("response","mean_se","prediction_variance","desirability","overlay"),level=.95) {
  quantity <- match.arg(quantity)
  multi <- inherits(object,"mix_multiopt")
  if(!multi&&!inherits(object,"mix_fit")) .mix_stop("Requires a mix_fit or mix_multiopt object.")
  if(multi != (quantity%in%c("desirability","overlay"))) .mix_stop("Response and uncertainty require a single fit; desirability and overlay require mix_multiopt.")
  fits <- if(multi) object$fits else list(object)
  sp <- object$spec; path <- .mix_binary_path(sp,.mix_count(resolution,"resolution",2L,301L),component)
  if(path$dimension!=1L) .mix_stop("A nondegenerate composition segment is required.")
  pn <- unique(unlist(lapply(fits,function(f) f$process),use.names=FALSE))
  amounts <- unique(unlist(lapply(fits,function(f) f$amount$column),use.names=FALSE))
  if(is.null(process)) process <- if(length(amounts)==1L) amounts else if(length(pn)==1L) pn else NULL
  if(!is.character(process)||length(process)!=1L||is.na(process)||!process%in%pn) .mix_stop("Select one fitted numeric process variable.")
  ranges <- lapply(pn,function(nm) {
    rr <- lapply(Filter(function(f) nm%in%f$process,fits),function(f) range(f$data[[nm]]))
    c(max(vapply(rr,function(a) a[1L],numeric(1))),min(vapply(rr,function(a) a[2L],numeric(1))))
  }); names(ranges)<-pn
  if(any(vapply(ranges,function(r) any(!is.finite(r))||r[1]>r[2],logical(1)))) .mix_stop("No common process range across fits.")
  r <- ranges[[process]]; lim <- process_range %||% r
  if(!is.numeric(lim)||length(lim)!=2L||any(!is.finite(lim))||lim[1]>=lim[2]||lim[1]<r[1]||lim[2]>r[2]) .mix_stop("process_range must increase within the common observed range.")
  nz <- .mix_count(process_resolution,"process_resolution",2L,301L)
  z <- process_levels %||% seq(lim[1],lim[2],length.out=nz)
  if(!is.numeric(z)||length(z)<2L||length(z)>301L||any(!is.finite(z))||any(diff(z)<=0)||min(z)<lim[1]||max(z)>lim[2]) .mix_stop("process_levels must increase within process_range (2 to 301 levels).")
  fixed_names <- setdiff(pn,process)
  fixed <- process_values %||% if(multi) object$process_values[fixed_names] else vapply(fixed_names,function(nm) stats::median(object$data[[nm]]),numeric(1))
  if(!is.numeric(fixed)||length(fixed)!=length(fixed_names)||anyDuplicated(names(fixed))||!setequal(names(fixed),fixed_names)||any(!is.finite(fixed))) .mix_stop("Supply a named fixed setting for every other process variable only.")
  for(nm in fixed_names) if(fixed[[nm]]<ranges[[nm]][1]||fixed[[nm]]>ranges[[nm]][2]) .mix_stop("Fixed process setting outside common range: ",nm)
  if(length(level)!=1L||!is.numeric(level)||!is.finite(level)||level<=0||level>=1) .mix_stop("Invalid confidence level.")
  if(multi&&!is.null(offset_value)) .mix_stop("Multiresponse plots use stored response offsets.")
  if(!multi&&is.null(object$offset)&&!is.null(offset_value)) .mix_stop("offset_value requires a fitted offset.")
  nx <- nrow(path$compositions); nd <- path$compositions[rep(seq_len(nx),times=length(z)),,drop=FALSE]; rownames(nd)<-NULL
  nd[[process]] <- rep(z,each=nx)
  for(nm in fixed_names) nd[[nm]] <- fixed[[nm]]
  for(nm in amounts) if(any(nd[[nm]]<=0)) .mix_stop("Mixture amount must remain positive.")
  d <- data.frame(.x=nd[[path$component]],.z=nd[[process]])
  predict_one <- function(f,off,interval) {
    settings <- vapply(f$process,function(nm) if(nm==process) z[1L] else fixed[[nm]],numeric(1))
    .mix_opt_settings(f,settings,off)
    p <- mix_predict(f,nd,interval=interval,level=level,new_offset=if(is.null(off)) NULL else rep(off,nrow(nd)))
    p[,seq.int(ncol(nd)+1L,ncol(p)),drop=FALSE]
  }
  Y <- D <- pass <- NULL; obs <- NULL
  if(!multi) {
    p <- predict_one(object,offset_value,if(quantity=="response") "none" else "confidence")
    d$.prediction <- p$.prediction
    if(quantity!="response") {d$.se <- p$.se_link; d$.variance <- d$.se^2}
    d$.value <- switch(quantity,response=d$.prediction,mean_se=d$.se,prediction_variance=d$.variance)
    keep <- rep(TRUE,nrow(object$data))
    for(nm in fixed_names) keep <- keep & abs(object$data[[nm]]-fixed[[nm]])<=sp$tol
    if(!is.null(offset_value)) keep <- keep & abs(object$offset-offset_value)<=sp$tol
    keep <- keep & object$data[[process]]>=min(z) & object$data[[process]]<=max(z)
    obs <- data.frame(.x=object$data[[path$component]][keep],.z=object$data[[process]][keep],.response=object$y[keep])
  } else {
    resp <- names(fits); Y <- D <- matrix(NA_real_,nrow(nd),length(resp),dimnames=list(NULL,resp)); pass <- matrix(FALSE,nrow(nd),length(resp),dimnames=list(NULL,resp))
    for(nm in resp) {
      f <- fits[[nm]]; s <- object$settings[[nm]]; off <- if(is.null(f$offset)) NULL else object$offset_values[[nm]]
      Y[,nm] <- predict_one(f,off,"none")$.prediction
      D[,nm] <- .mix_desirability(Y[,nm],object$goals[[nm]],s$low,s$high,s$target,s$weight %||% 1,s$weight_low %||% (s$weight %||% 1),s$weight_high %||% (s$weight %||% 1))
      pass[,nm] <- is.finite(Y[,nm]) & Y[,nm]>=object$limits[nm,1]-object$response_tol & Y[,nm]<=object$limits[nm,2]+object$response_tol
    }
    d$.desirability <- .mix_multi_geomean(D,object$response_weights[resp])
    dose <- if(length(amounts)) nd[[amounts[1L]]] else rep(object$amount,nrow(nd))
    if(!is.null(object$costs)&&length(amounts)>1L&&any(vapply(amounts,function(nm) any(abs(nd[[nm]]-dose)>sp$tol*pmax(1,abs(dose))),logical(1)))) .mix_stop("Cost requires matching amount variables across responses.")
    d$.cost <- if(is.null(object$costs)) NA_real_ else drop(as.matrix(nd[sp$components])%*%object$costs[sp$components])*dose/sp$total
    d$.budget_pass <- if(is.null(object$budget)) TRUE else is.finite(d$.cost)&d$.cost<=object$budget+object$opt_tol
    d$.desirability_pass <- if(is.null(object$min_desirability)) TRUE else is.finite(d$.desirability)&d$.desirability>=object$min_desirability-object$opt_tol
    d$.feasible <- rowSums(pass)==length(resp)&d$.budget_pass&d$.desirability_pass&is.finite(d$.desirability)&(is.null(object$costs)|is.finite(d$.cost))
    d$.value <- if(quantity=="overlay") as.numeric(d$.feasible) else d$.desirability
  }
  if(any(!is.finite(d$.value))) .mix_stop("Nonfinite grid values; check model estimability and covariance.")
  list(grid=d,newdata=nd,path=path,process=process,process_levels=z,process_values=fixed,quantity=quantity,level=level,observed=obs,predictions=Y,desirabilities=D,pass=pass,amount=process%in%amounts,response=if(multi) NULL else object$response)
}

.mix_binary_process_plot <- function(object,type,resolution,extra,language,engine,views,file,width,height,dpi) {
  tr <- function(en,pt) if(language=="pt") pt else en
  surface <- type%in%c("binary_process_surface","binary_process_wireframe","binary_amount_surface")
  quantity <- if(type=="binary_process_desirability") "desirability" else if(type=="binary_process_overlay") "overlay" else if(type=="binary_process_uncertainty") extra$quantity %||% "mean_se" else "response"
  if(type=="binary_process_uncertainty"&&!quantity%in%c("mean_se","prediction_variance")) .mix_stop("Uncertainty quantity must be mean_se or prediction_variance.")
  proc <- extra[["process"]]
  if(type=="binary_amount_surface") {
    if(!inherits(object,"mix_fit")||is.null(object$amount$column)) .mix_stop("Amount surface requires mix_fit_amount.")
    proc <- object$amount$column
  }
  a <- mix_binary_process_data(object,process=proc,resolution=resolution,process_resolution=extra$process_resolution %||% if(type=="binary_process_profiles") 5L else resolution,component=extra$component,process_range=extra$process_range,process_levels=extra$process_levels,process_values=extra$process_values,offset_value=extra$offset_value,quantity=quantity,level=extra$level %||% .95)
  d <- a$grid; x <- a$path$compositions[[a$path$component]]; z <- a$process_levels
  unit <- if(a$path$spec$total==100&&identical(a$path$spec$units,"proportion")) "%" else if(language=="pt"&&identical(a$path$spec$units,"proportion")) "propor\u00e7\u00e3o" else a$path$spec$units
  xl <- paste0(a$path$component," (",unit,")"); yl <- a$process
  vl <- switch(quantity,response=a$response,mean_se=tr("Mean SE (link scale)","EP da m\u00e9dia (escala do preditor)"),prediction_variance=tr("Mean variance (link scale)","Vari\u00e2ncia da m\u00e9dia (escala do preditor)"),desirability=tr("Global desirability","Desejabilidade global"),overlay=tr("Nominal feasibility","Viabilidade nominal"))
  cap <- tr("Model evaluated over marginal process ranges; joint design support not guaranteed.","Modelo avaliado nos limites marginais do processo; suporte experimental conjunto n\u00e3o garantido.")
  if(length(a$process_values)) cap<-paste(cap,paste(names(a$process_values),format(a$process_values),sep="=",collapse="; "))
  if(surface) {
    M <- matrix(d$.value,nrow=length(x),ncol=length(z)); wire <- type=="binary_process_wireframe"
    if(engine=="plotly") {
      if(!requireNamespace("plotly",quietly=TRUE)) .mix_stop("Install plotly for interactive surfaces.")
      if(wire) {
        # Separate every grid line with NA so unrelated lines are not connected.
        xx <- c(rep(c(x,NA_real_),times=length(z)),unlist(lapply(x,function(v) c(rep(v,length(z)),NA_real_))))
        yy <- c(unlist(lapply(z,function(v) c(rep(v,length(x)),NA_real_))),rep(c(z,NA_real_),times=length(x)))
        zz <- c(as.vector(rbind(M,NA_real_)),as.vector(rbind(t(M),NA_real_)))
        p <- plotly::plot_ly(x=xx,y=yy,z=zz,type="scatter3d",mode="lines",line=list(color="#0072B2",width=2),connectgaps=FALSE,showlegend=FALSE)
      } else p <- plotly::plot_ly(x=x,y=z,z=t(M),type="surface")
      return(plotly::layout(p,scene=list(xaxis=list(title=xl),yaxis=list(title=yl),zaxis=list(title=vl)),title=cap))
    }
    opened <- .mix_open_device(file,width,height,dpi); if(opened) on.exit(grDevices::dev.off(),add=TRUE)
    nviews <- .mix_count(views,"views",1L,4L); az <- rep(extra$azimuth %||% c(45,225),length.out=nviews)
    old <- graphics::par(mfrow=c(1,nviews)); on.exit(graphics::par(old),add=TRUE,after=FALSE)
    zr <- range(M); if(diff(zr)==0) zr<-zr+c(-1,1)*max(1,abs(zr[1]))*.01
    for(i in seq_len(nviews)) graphics::persp(x,z,M,zlim=zr,theta=az[i],phi=extra$elevation %||% 25,xlab=xl,ylab=yl,zlab=vl,col=if(wire) NA else "#80B1D3",border="grey40",ticktype="detailed",main=extra$main %||% vl)
    return(invisible(a))
  }
  if(engine=="base") .mix_stop("Use ggplot2 or plotly for two-dimensional process plots.")
  p <- ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.z))
  if(type=="binary_process_profiles") {
    p <- ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.value,colour=factor(.data$.z),group=.data$.z))+ggplot2::geom_line()+ggplot2::scale_colour_viridis_d()+ggplot2::labs(y=vl,colour=yl)
    if(nrow(a$observed)&&isTRUE(extra$show_design %||% TRUE)) {obs<-a$observed[ a$observed$.z%in%z,,drop=FALSE]; p<-p+ggplot2::geom_point(data=obs,ggplot2::aes(.data$.x,.data$.response,colour=factor(.data$.z)),inherit.aes=FALSE)}
  } else if(quantity=="overlay") {
    d$.status <- factor(d$.feasible,levels=c(FALSE,TRUE),labels=c(tr("Fails","N\u00e3o atende"),tr("Passes","Atende")))
    p <- ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.z,colour=.data$.status,shape=.data$.status))+ggplot2::geom_point()+ggplot2::scale_colour_manual(values=c("#D55E00","#0072B2"),drop=FALSE)+ggplot2::labs(colour=vl,shape=vl,y=yl)
    cap<-paste(cap,tr("Evaluated nodes only; no interpolation or predictive probability.","Apenas pontos avaliados; sem interpola\u00e7\u00e3o ou probabilidade preditiva."))
  } else {
    regular <- length(z)==2L||max(abs(diff(z)-diff(z)[1L]))<=1e-8*max(1,abs(diff(z)[1L]))
    if(regular) p<-p+ggplot2::geom_raster(ggplot2::aes(fill=.data$.value)) else p<-p+ggplot2::geom_point(ggplot2::aes(colour=.data$.value))+ggplot2::scale_colour_viridis_c(name=vl)
    if(regular) p<-p+ggplot2::scale_fill_viridis_c(name=vl,limits=if(quantity=="desirability") c(0,1) else NULL)
    if(regular&&type=="binary_process_contour"&&diff(range(d$.value))>0) p<-p+ggplot2::geom_contour(ggplot2::aes(z=.data$.value),bins=.mix_count(extra$bins %||% 10L,"bins",1L,100L),colour="white",linewidth=.35)
    if(!is.null(a$observed)&&nrow(a$observed)&&isTRUE(extra$show_design %||% TRUE)) p<-p+ggplot2::geom_point(data=a$observed,ggplot2::aes(.data$.x,.data$.z),inherit.aes=FALSE,shape=21,fill="white",size=1.5)
    p<-p+ggplot2::labs(y=yl)
  }
  sec <- ggplot2::waiver()
  if(length(a$path$other)&&!identical(extra$secondary_axis,FALSE)) {total_free<-a$path$free_total; sec<-ggplot2::sec_axis(~total_free-.,name=paste0(a$path$other," (",unit,")"))}
  p<-p+mix_graphics_theme()+ggplot2::scale_x_continuous(name=xl,sec.axis=sec)+ggplot2::coord_cartesian(xlim=range(x),ylim=if(type=="binary_process_profiles") NULL else range(z))+ggplot2::labs(caption=cap)
  if(engine=="plotly") p<-mix_interactive(p)
  if(!is.null(file)) mix_export_plot(p,file,width,height,dpi)
  p
}
