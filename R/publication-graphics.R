#' Component-effect biplot following Cornell's GH factorization
#' @param object A mix_multi_fit with complete unweighted linear Scheffe Gaussian models.
#' @param reference Feasible common reference composition; defaults to specification center.
#' @param directions Named vector of maximize/minimize directions (default maximize).
#' @param language en or pt.
#' @param plot Return graphical representation as well.
#' @return Adjusted effects, GH markers, singular values, rank-two reconstruction, quality and plot.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' d$z <- with(d, 5*A + 3*B + 2*C) + rep(c(.05, -.05), nrow(d)/2)
#' mf <- mix_multi_fit(c("y", "z"), d, sp, model = "scheffe_linear")
#' mix_effect_biplot(mf, plot = FALSE)$effects
#' @export
mix_effect_biplot <- function(object, reference=NULL, directions=NULL, language=c("en","pt"), plot=TRUE) {
  language <- match.arg(language)
  if(!inherits(object,"mix_multi_fit") || length(object$fits)<2L) .mix_stop("Supply at least two fitted responses.")
  sp <- object$spec; fits <- object$fits; resp <- names(fits); cc <- sp$components
  valid <- vapply(fits,function(f) inherits(f,"mix_fit") && f$engine=="lm" && f$model=="scheffe_linear" &&
    !length(f$process) && is.null(f$offset) && all(f$weights==1) && ncol(f$X)==sp$q && identical(f$spec,sp),logical(1))
  if(!all(valid)) .mix_stop("Cornell GH requires full unweighted Gaussian linear Scheffe models without process or offset.")
  if(!all(vapply(fits,function(f) identical(f$data[cc],fits[[1L]]$data[cc]),logical(1)))) .mix_stop("Responses require common observation rows.")
  ref <- reference %||% sp$center
  if(!is.null(names(ref))) {if(anyDuplicated(names(ref)) || !setequal(names(ref),cc)) .mix_stop("Invalid reference names."); ref <- ref[cc]}
  ref <- as.numeric(ref)
  if(!.mix_feasible(ref,sp)) .mix_stop("Reference must be feasible.")
  if(is.null(directions)) directions <- stats::setNames(rep("maximize",length(resp)),resp)
  if(!is.character(directions)||anyNA(directions)||anyDuplicated(names(directions))||!setequal(names(directions),resp)||any(!directions%in%c("maximize","minimize"))) .mix_stop("Supply maximize/minimize for each response.")
  signs <- ifelse(directions[resp]=="maximize",1,-1)
  norms <- vapply(fits,function(f) sqrt(sum((f$y-mean(f$y))^2)),numeric(1))
  if(any(!is.finite(norms)|norms<=0)) .mix_stop("Constant or nonfinite observed response cannot be standardized.")
  D <- matrix(0,sp$q,sp$q,dimnames=list(cc,cc))
  for(i in seq_len(sp$q)) {
    d <- .mix_cox_direction(ref,i,sp); lim <- .mix_path_limits(ref,d,sp)
    if(any(!is.finite(lim))||lim[1]>lim[2]) .mix_stop("Invalid Cox trajectory.")
    D[i,] <- diff(lim)*d
  }
  # Contrast predictions at feasible endpoints; equivalent to D times linear coefficients
  # and avoids assuming the fit basis is expressed in original rather than normalized units.
  E <- matrix(0,sp$q,length(resp),dimnames=list(cc,resp))
  for(i in seq_len(sp$q)) {
    d <- .mix_cox_direction(ref,i,sp); lim <- .mix_path_limits(ref,d,sp)
    nd <- as.data.frame(sweep(outer(lim,d),2,ref,"+")); names(nd)<-cc
    E[i,] <- vapply(fits,function(f) diff(mix_predict(f,nd)$.prediction),numeric(1))*signs/norms
  }
  z <- .mix_gh_factor(E)
  G <- data.frame(component=cc,axis1=z$G[,1],axis2=z$G[,2]); H <- data.frame(response=resp,axis1=z$H[,1],axis2=z$H[,2])
  p <- NULL
  if(isTRUE(plot)) {
    p <- ggplot2::ggplot(G,ggplot2::aes(.data$axis1,.data$axis2))+
      ggplot2::geom_hline(yintercept=0,colour="grey75")+ggplot2::geom_vline(xintercept=0,colour="grey75")+
      ggplot2::geom_point(shape=17,colour="#0072B2",size=2.5)+ggplot2::geom_text(ggplot2::aes(label=.data$component),vjust=-.6)+
      ggplot2::geom_segment(data=H,ggplot2::aes(x=0,y=0,xend=.data$axis1,yend=.data$axis2),inherit.aes=FALSE,colour="#D55E00",arrow=grid::arrow(length=grid::unit(.12,"inches")))+
      ggplot2::geom_text(data=H,ggplot2::aes(.data$axis1,.data$axis2,label=.data$response),inherit.aes=FALSE,vjust=-.6,colour="#D55E00")+
      ggplot2::coord_equal()+mix_graphics_theme()+ggplot2::labs(x=if(language=="pt") "Fator 1" else "Factor 1",y=if(language=="pt") "Fator 2" else "Factor 2",
        subtitle=paste0(if(language=="pt") "Energia retida: " else "Retained squared norm: ",round(100*z$quality,2),"%"))
  }
  out <- c(z,list(effects=E,direction_matrix=D,reference=stats::setNames(ref,cc),response_norms=norms,directions=directions[resp],components=G,responses=H,plot=p))
  class(out)<-"mix_effect_biplot"; out
}

.mix_gh_factor <- function(E) {
  s <- svd(E); tol <- max(dim(E))*max(s$d)*sqrt(.Machine$double.eps); r <- sum(s$d>tol)
  if(r==0L) .mix_stop("Component effect matrix has zero numerical rank.")
  k <- min(2L,r); G <- matrix(0,nrow(E),2L); H <- matrix(0,ncol(E),2L)
  G[,seq_len(k)] <- s$u[,seq_len(k),drop=FALSE]; H[,seq_len(k)] <- sweep(s$v[,seq_len(k),drop=FALSE],2,s$d[seq_len(k)],"*")
  # Deterministic orientation, except for rotations in tied singular subspaces.
  for(j in seq_len(k)) if(G[which.max(abs(G[,j])),j]<0) {G[,j]<- -G[,j]; H[,j]<- -H[,j]}
  dimnames(G)<-list(rownames(E),c("axis1","axis2")); dimnames(H)<-list(colnames(E),c("axis1","axis2"))
  list(G=G,H=H,reconstruction=G%*%t(H),singular_values=s$d,rank=r,rank_tolerance=tol,quality=sum(s$d[seq_len(k)]^2)/sum(s$d^2),component_magnitude=sqrt(rowSums(E^2)))
}

#' Publication theme for ggplot figures
#' @param base_size Font size in points.
#' @param base_family Font family installed on the target device.
#' @return A ggplot2 theme with no change to scales or coordinate geometry.
#' @examples
#' ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
#'   ggplot2::geom_point() + mix_graphics_theme(base_size = 12)
#' @export
mix_graphics_theme <- function(base_size=11, base_family="sans") {
  if(!is.numeric(base_size)||length(base_size)!=1L||!is.finite(base_size)||base_size<=0||!is.character(base_family)||length(base_family)!=1L||is.na(base_family)) .mix_stop("Invalid font settings.")
  ggplot2::theme_minimal(base_size=base_size,base_family=base_family)+ggplot2::theme(panel.grid.minor=ggplot2::element_blank(),plot.title=ggplot2::element_text(face="bold"),legend.position="right",plot.background=ggplot2::element_rect(fill="white",colour=NA))
}

#' Accessible categorical or sequential colour palette
#' @param n Number of colours (categorical maximum eight).
#' @param type categorical or sequential.
#' @param option Viridis palette option for sequential colours.
#' @return Character vector of colours; use shapes and line types as additional encodings.
#' @examples
#' mix_graphics_palette(3, type = "categorical")
#' @export
mix_graphics_palette <- function(n=8L,type=c("categorical","sequential"),option="D") {
  n <- .mix_count(n,"n",minimum=1L); type<-match.arg(type)
  if(type=="categorical") {
    if(n>8L) .mix_stop("Categorical palette supports at most eight distinct colours.")
    return(c("#0072B2","#E69F00","#009E73","#D55E00","#CC79A7","#56B4E9","#000000","#F0E442")[seq_len(n)])
  }
  if(!requireNamespace("viridisLite",quietly=TRUE)) .mix_stop("Install viridisLite for sequential palettes.")
  viridisLite::viridis(n,option=option)
}

#' Export an existing static or interactive plot
#' @param object A ggplot or Plotly htmlwidget.
#' @param file Output PDF, SVG, PNG, TIFF or HTML path.
#' @param width,height Dimensions in inches for static plots.
#' @param dpi Raster resolution (e.g. 300 or 600).
#' @param selfcontained Embed HTML dependencies (requires Pandoc); FALSE keeps adjacent assets.
#' @return Invisibly, the output path. HTML assets must travel with non-self-contained HTML.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' path <- tempfile(fileext = ".pdf")
#' mix_export_plot(mix_plot(f, "binary_response"), path)
#' file.exists(path)
#' unlink(path)
#' @export
mix_export_plot <- function(object,file,width=7,height=6,dpi=300,selfcontained=FALSE) {
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||!dir.exists(dirname(file))) .mix_stop("Provide a valid output path in an existing directory.")
  if(!all(vapply(list(width,height,dpi),is.numeric,logical(1)))||any(!is.finite(c(width,height,dpi)))||any(c(width,height,dpi)<=0)||any(lengths(list(width,height,dpi))!=1L)) .mix_stop("Invalid device dimensions or dpi.")
  ext <- tolower(tools::file_ext(file))
  if(ext=="html") {
    if(!inherits(object,"htmlwidget")) .mix_stop("HTML export requires an interactive widget.")
    if(!requireNamespace("htmlwidgets",quietly=TRUE)) .mix_stop("Install htmlwidgets for HTML export.")
    if(!is.logical(selfcontained)||length(selfcontained)!=1L||is.na(selfcontained)) .mix_stop("Invalid selfcontained setting.")
    # Default libdir is derived from file name; never pass a shared asset directory.
    htmlwidgets::saveWidget(object,file,selfcontained=selfcontained)
  } else {
    if(!inherits(object,"ggplot")) .mix_stop("Static export requires a ggplot; use mix_plot(file=...) for native base graphics.")
    opened <- .mix_open_device(file,width,height,dpi); if(opened) on.exit(grDevices::dev.off(),add=TRUE)
    print(object)
  }
  invisible(file)
}

#' Convert a compatible ggplot to an interactive plot
#' @param object A ggplot or existing Plotly widget.
#' @param tooltip ggplotly tooltip fields.
#' @return Plotly widget; complex layers may not translate identically.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   mix_interactive(mix_plot(f, "binary_response"))
#' }
#' @export
mix_interactive <- function(object,tooltip="all") {
  if(inherits(object,"plotly")) return(object)
  if(!inherits(object,"ggplot")) .mix_stop("Provide a ggplot or Plotly widget.")
  if(!requireNamespace("plotly",quietly=TRUE)) .mix_stop("Install plotly for interactive graphics.")
  plotly::ggplotly(object,tooltip=tooltip)
}
