# Shared ternary geometry and editorial frame (09A).
.mix_ternary_boundary <- function(spec) {
  if(spec$q != 3L) .mix_stop("Ternary graphics require exactly three components.")
  if(!identical((spec$region %||% list(type="polytope"))$type, "polytope")) return(NULL)
  V <- mix_vertices(spec)
  if(!nrow(V)) .mix_stop("No feasible vertices for ternary graphics.")
  xy <- .mix_barycentric_xy(V[spec$components])
  h <- if(nrow(V)<=2L) seq_len(nrow(V)) else grDevices::chull(xy$.x, xy$.y)
  V[h,,drop=FALSE]
}

.mix_ternary_frame <- function(p, spec, language="en", show_region=TRUE) {
  language <- match.arg(language,c("en","pt"))
  v <- data.frame(.x=c(0,1,.5),.y=c(0,0,sqrt(3)/2),lab=spec$components)
  tri <- v[c(1,2,3,1),,drop=FALSE]
  p <- p + ggplot2::geom_path(data=tri,ggplot2::aes(.data$.x,.data$.y),inherit.aes=FALSE,colour="grey65")
  if(isTRUE(show_region)) {
    V <- .mix_ternary_boundary(spec)
    if(!is.null(V)) {
      xy <- .mix_barycentric_xy(V)
      if(nrow(xy)==1L) p <- p + ggplot2::geom_point(data=xy,ggplot2::aes(.data$.x,.data$.y),inherit.aes=FALSE,shape=1,size=3)
      else p <- p + ggplot2::geom_path(data=xy[c(seq_len(nrow(xy)),1L),,drop=FALSE],ggplot2::aes(.data$.x,.data$.y),inherit.aes=FALSE,colour="grey20",linewidth=.55)
    }
  }
  p + ggplot2::geom_text(data=v,ggplot2::aes(.data$.x,.data$.y,label=.data$lab),inherit.aes=FALSE,vjust=c(1.7,1.7,-.7))+
    ggplot2::coord_equal(xlim=c(-.08,1.08),ylim=c(-.08,1),clip="off",expand=FALSE)+
    ggplot2::theme_void(base_size=11)+ggplot2::theme(legend.position="right",plot.margin=ggplot2::margin(12,16,12,16),plot.title=ggplot2::element_text(face="bold"))
}

# Conforming triangular subdivisions of a convex feasible polygon.
# Duplicated vertices at fan seams are intentional; adjacent fans use the same edge nodes.
.mix_ternary_mesh <- function(spec,resolution=30L) {
  n <- .mix_count(resolution,"resolution",1L)
  if(n>100L) .mix_stop("Ternary mesh resolution is limited to 100 per fan triangle.")
  V <- .mix_ternary_boundary(spec)
  if(is.null(V)) .mix_stop("Continuous ternary contours currently require a polytope; use a finite-support map for curved regions.")
  if(nrow(V)<3L || qr(sweep(as.matrix(V),2L,colMeans(V),"-"),tol=spec$tol)$rank<2L)
    .mix_stop("A two-dimensional feasible region is required for contours; use a design map for a line or singleton.")
  if(as.double(nrow(V))*n^2>100000) .mix_stop("Ternary mesh exceeds 100000 triangles; reduce resolution.")
  ij <- expand.grid(i=0:n,j=0:n); ij <- ij[ij$i+ij$j<=n,,drop=FALSE]
  idx <- matrix(NA_integer_,n+1L,n+1L); idx[cbind(ij$i+1L,ij$j+1L)] <- seq_len(nrow(ij))
  cells <- vector("list",n^2); k <- 0L
  for(i in 0:(n-1L)) for(j in 0:(n-1L-i)) {
    k <- k+1L; cells[[k]] <- c(idx[i+1L,j+1L],idx[i+2L,j+1L],idx[i+1L,j+2L])
    if(i+j<n-1L) {k <- k+1L; cells[[k]] <- c(idx[i+2L,j+1L],idx[i+2L,j+2L],idx[i+1L,j+2L])}
  }
  T <- do.call(rbind,cells); center <- colMeans(V); W <- as.matrix(V)
  nodes <- vector("list",nrow(V)); faces <- nodes
  for(a in seq_len(nrow(V))) {
    b <- if(a==nrow(V)) 1L else a+1L
    nodes[[a]] <- (1-(ij$i+ij$j)/n)%o%center + (ij$i/n)%o%W[a,] + (ij$j/n)%o%W[b,]
    faces[[a]] <- T+(a-1L)*nrow(ij)
  }
  X <- as.data.frame(do.call(rbind,nodes)); names(X) <- spec$components
  if(any(!vapply(seq_len(nrow(X)),function(i).mix_feasible(unlist(X[i,]),spec),logical(1)))) .mix_stop("Mesh contains infeasible nodes.")
  list(nodes=X,faces=do.call(rbind,faces),boundary=V)
}

# Clip a polygon with piecewise-linear scalar z at a level (Sutherland-Hodgman).
.mix_clip_level <- function(P,level,above=TRUE) {
  if(!nrow(P)) return(P)
  inside <- if(above) P[,3]>=level else P[,3]<=level
  out <- vector("list",2L*nrow(P)); k <- 0L
  for(i in seq_len(nrow(P))) {
    j <- if(i==1L) nrow(P) else i-1L
    if(inside[i]!=inside[j]) {
      a <- P[j,]; b <- P[i,]; w <- (level-a[3])/(b[3]-a[3])
      k <- k+1L; out[[k]] <- c(a[1:2]+w*(b[1:2]-a[1:2]),level)
    }
    if(inside[i]) {k <- k+1L; out[[k]] <- P[i,]}
  }
  if(!k) return(matrix(numeric(),0L,3L))
  do.call(rbind,out[seq_len(k)])
}

.mix_ternary_layers <- function(xy,z,faces,breaks,filled=FALSE) {
  P <- cbind(as.matrix(xy),z); out <- list(); k <- 0L
  for(i in seq_len(nrow(faces))) {
    S <- P[faces[i,],,drop=FALSE]; r <- range(S[,3])
    if(filled) {
      for(j in which(utils::head(breaks,-1L)<=r[2] & utils::tail(breaks,-1L)>=r[1])) {
        # Flat triangles on a cut belong to only one interval (right-open except last).
        if(r[1]==r[2] && j<length(breaks)-1L && r[1]==breaks[j+1L]) next
        Q <- .mix_clip_level(.mix_clip_level(S,breaks[j],TRUE),breaks[j+1L],FALSE)
        if(nrow(Q)<3L) next
        area <- abs(sum(Q[,1]*Q[c(2:nrow(Q),1L),2]-Q[,2]*Q[c(2:nrow(Q),1L),1]))/2
        if(area<=.Machine$double.eps) next
        k <- k+1L; out[[k]] <- data.frame(.x=Q[,1],.y=Q[,2],.group=k,.band=j)
      }
    } else {
      if(r[1]==r[2]) next
      for(j in which(breaks>=r[1] & breaks<=r[2])) {
        lev <- breaks[j]; Q <- matrix(numeric(),0L,2L)
        for(e in 1:3) {
          a <- S[e,]; b <- S[if(e==3L) 1L else e+1L,]
          if(a[3]==lev) Q <- rbind(Q,a[1:2])
          if((a[3]<lev && b[3]>lev)||(a[3]>lev && b[3]<lev)) Q <- rbind(Q,a[1:2]+(lev-a[3])/(b[3]-a[3])*(b[1:2]-a[1:2]))
        }
        Q <- unique(Q)
        if(nrow(Q)==2L) {k <- k+1L; out[[k]] <- data.frame(.x=Q[1,1],.y=Q[1,2],.xend=Q[2,1],.yend=Q[2,2],.level=lev)}
      }
    }
  }
  if(k) return(do.call(rbind,out))
  if(filled) data.frame(.x=numeric(),.y=numeric(),.group=integer(),.band=integer()) else data.frame(.x=numeric(),.y=numeric(),.xend=numeric(),.yend=numeric(),.level=numeric())
}

.mix_ternary_plot_mesh <- function(fit,type,resolution,level=.95,process_values=NULL,offset_value=NULL,
                                  language="en",bins=10L,show_design=FALSE) {
  language <- match.arg(language,c("en","pt")); bins <- .mix_count(bins,"bins",2L)
  if(bins>50L) .mix_stop("Use at most 50 contour intervals.")
  spec <- fit$spec; M <- .mix_ternary_mesh(spec,resolution)
  settings <- .mix_opt_settings(fit,process_values,offset_value); nd <- M$nodes
  for(nm in names(settings$process)) nd[[nm]] <- settings$process[[nm]]
  uncertainty <- type %in% c("prediction_variance","mean_se")
  pr <- mix_predict(fit,nd,interval=if(uncertainty) "confidence" else "none",level=level,
                    new_offset=if(is.null(settings$offset)) NULL else rep(settings$offset,nrow(nd)))
  z <- if(type=="prediction_variance") pr$.se_link^2 else if(type=="mean_se") pr$.se_link else pr$.prediction
  if(any(!is.finite(z))) .mix_stop("Non-finite fitted values on feasible mesh; revise model or bounds.")
  xy <- .mix_barycentric_xy(M$nodes); rr <- range(z); constant <- diff(rr)==0
  filled <- type %in% c("ternary_filled","heatmap") || constant
  cuts <- if(constant) rr[1]+c(-1,1)*max(1,abs(rr[1]))*1e-8 else seq(rr[1],rr[2],length.out=bins+1L)
  layers <- .mix_ternary_layers(xy,z,M$faces,if(filled) cuts else cuts[-c(1,length(cuts))],filled)
  label <- if(type=="prediction_variance") if(language=="pt") "Vari\u00e2ncia da m\u00e9dia (escala do preditor linear)" else "Mean variance (linear predictor scale)" else if(type=="mean_se") if(language=="pt") "EP da m\u00e9dia (escala do preditor linear)" else "Mean SE (linear predictor scale)" else if(language=="pt") "Resposta prevista" else "Predicted response"
  p <- ggplot2::ggplot()
  if(filled) {
    labels <- if(constant) format(rr[1],digits=6) else paste(format(utils::head(cuts,-1),digits=5),format(utils::tail(cuts,-1),digits=5),sep=if(language=="pt") " a " else " to ")
    layers$.band <- factor(layers$.band,levels=seq_along(labels),labels=labels)
    p <- p+ggplot2::geom_polygon(data=layers,ggplot2::aes(.data$.x,.data$.y,group=.data$.group,fill=.data$.band),colour=NA)+ggplot2::scale_fill_viridis_d(name=label,drop=FALSE)
  } else p <- p+ggplot2::geom_segment(data=layers,ggplot2::aes(x=.data$.x,y=.data$.y,xend=.data$.xend,yend=.data$.yend,colour=.data$.level),linewidth=.5)+ggplot2::scale_colour_viridis_c(name=label,limits=rr)
  p <- .mix_ternary_frame(p,spec,language)
  if(isTRUE(show_design)) {
    d <- fit$data
    for(nm in names(settings$process)) d <- d[abs(d[[nm]]-settings$process[[nm]])<=spec$tol,,drop=FALSE]
    if(!is.null(settings$offset)) {
      off <- fit$offset
      if(!is.null(fit$offset_name)&&fit$offset_name%in%names(d)) d <- d[abs(d[[fit$offset_name]]-settings$offset)<=spec$tol,,drop=FALSE]
      else if(!is.null(off) && !all(abs(off-settings$offset)<=spec$tol)) d <- d[FALSE,,drop=FALSE]
    }
    if(nrow(d)) p <- p+ggplot2::geom_point(data=.mix_barycentric_xy(d[spec$components]),ggplot2::aes(.data$.x,.data$.y),inherit.aes=FALSE,shape=21,fill="white",colour="black",size=1.8)
  }
  setting_text <- paste(c(if(length(settings$process)) paste(names(settings$process),signif(settings$process,5),sep="="),if(!is.null(settings$offset)) paste0("offset=",signif(settings$offset,5))),collapse="; ")
  p+ggplot2::labs(title=label,subtitle=if(nzchar(setting_text)) setting_text else NULL,caption=if(language=="pt") "Interpola\u00e7\u00e3o linear por tri\u00e2ngulos na regi\u00e3o vi\u00e1vel." else "Piecewise-linear interpolation inside the feasible region.")
}

.mix_ternary_points <- function(fit,resolution=30L,process_values=NULL,offset_value=NULL,language="en") {
  spec <- fit$spec
  if(spec$q!=3L) .mix_stop("Ternary points require exactly three components.")
  n <- .mix_count(resolution,"resolution",1L,100L)
  nd <- .mix_candidate_grid(spec,n,0L,1L)
  nd <- .mix_unique_rows(rbind(nd,fit$data[spec$components]))
  nd <- .mix_filter_feasible(nd,spec)
  if(!nrow(nd)) .mix_stop("No feasible candidate points.")
  settings <- .mix_opt_settings(fit,process_values,offset_value)
  for(nm in names(settings$process)) nd[[nm]] <- settings$process[[nm]]
  pr <- mix_predict(fit,nd,new_offset=if(is.null(settings$offset)) NULL else rep(settings$offset,nrow(nd)))
  d <- cbind(.mix_barycentric_xy(nd[spec$components]),.value=pr$.prediction)
  if(any(!is.finite(d$.value))) .mix_stop("Non-finite fitted values in point map.")
  .mix_ternary_frame(ggplot2::ggplot(),spec,language)+
    ggplot2::geom_point(data=d,ggplot2::aes(.data$.x,.data$.y,colour=.data$.value))+
    ggplot2::scale_colour_viridis_c(name=if(language=="pt") "Resposta prevista" else "Predicted response")+
    ggplot2::labs(caption=if(language=="pt") "Suporte finito; sem interpola\u00e7\u00e3o." else "Finite support; no interpolation.")
}
