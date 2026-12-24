# 09B: explicit simplicial geometry, in original composition units.
.mix_tetra_xyz <- function(X,total) {
  V <- rbind(c(0,0,0),c(1,0,0),c(.5,sqrt(3)/2,0),c(.5,sqrt(3)/6,sqrt(2/3)))
  (as.matrix(X)/total) %*% V
}

.mix_split_tetra <- function(T) {
  a<-T[1,]; b<-T[2,]; c<-T[3,]; d<-T[4,]
  ab<-(a+b)/2; ac<-(a+c)/2; ad<-(a+d)/2
  bc<-(b+c)/2; bd<-(b+d)/2; cd<-(c+d)/2
  list(rbind(a,ab,ac,ad),rbind(b,ab,bc,bd),rbind(c,ac,bc,cd),rbind(d,ad,bd,cd),
       rbind(ab,cd,ac,ad),rbind(ab,cd,ad,bd),rbind(ab,cd,bd,bc),rbind(ab,cd,bc,ac))
}

.mix_volume_mesh <- function(spec,subdivisions) {
  s <- .mix_count(subdivisions,"subdivisions",0L,3L)
  F <- mix_faces(spec,dimensions=2L)
  if(F$affine_dimension!=3L) .mix_stop("A full-dimensional tetrahedral region is required; use a feasible slice for lower dimensions.")
  V <- as.matrix(F$vertices[spec$components]); center <- colMeans(V)
  cells <- list()
  for(ids in F$vertex_ids) {
    W <- V[ids,,drop=FALSE]; mid <- colMeans(W)
    Z <- sweep(W,2,mid,"-"); Q <- svd(Z,nu=0,nv=2)$v
    uv <- Z %*% Q; idx <- grDevices::chull(uv[,1],uv[,2]); W <- W[idx,,drop=FALSE]
    for(i in 2:(nrow(W)-1L)) cells[[length(cells)+1L]] <- rbind(center,W[1,],W[i,],W[i+1L,])
  }
  if(length(cells)*8^s>50000) .mix_stop("Volume mesh exceeds 50000 tetrahedra; reduce subdivisions.")
  if(s) for(k in seq_len(s)) cells <- unlist(lapply(cells,.mix_split_tetra),recursive=FALSE)
  X <- as.data.frame(do.call(rbind,cells),check.names=FALSE); names(X)<-spec$components
  list(nodes=X,cells=matrix(seq_len(nrow(X)),ncol=4L,byrow=TRUE),boundary=F$vertices)
}

.mix_slice_spec <- function(spec,fixed) {
  if(!is.numeric(fixed)||is.null(names(fixed))||anyDuplicated(names(fixed))||any(!names(fixed)%in%spec$components)||any(!is.finite(fixed))) .mix_stop("Supply named finite fixed proportions.")
  free <- setdiff(spec$components,names(fixed)); if(length(free)!=3L) .mix_stop("A slice must leave exactly three free components.")
  if(any(fixed<spec$lower[names(fixed)]|fixed>spec$upper[names(fixed)])) .mix_stop("Fixed components violate bounds.")
  T <- spec$total-sum(fixed); if(T<=spec$tol) .mix_stop("Slice has no positive remaining total.")
  A <- spec$A; j <- match(names(fixed),spec$components); i<-match(free,spec$components)
  b <- spec$b; if(nrow(A)) b<-b-drop(A[,j,drop=FALSE]%*%fixed)
  mix_spec(free,total=T,lower=spec$lower[free],upper=pmin(spec$upper[free],T),A=A[,i,drop=FALSE],b=b,units=spec$units,tol=spec$tol)
}

.mix_spatial_values <- function(object,X,quantity,process_values,offset_value) {
  if(inherits(object,"mix_multiopt")) {
    if(quantity!="desirability") .mix_stop("Multiresponse spatial mesh currently supports nominal desirability only.")
    if(!is.null(process_values)||!is.null(offset_value)) .mix_stop("Multiresponse meshes use the optimization's stored settings.")
    resp<-names(object$fits); D<-matrix(NA_real_,nrow(X),length(resp))
    for(j in seq_along(resp)) {
      f<-object$fits[[j]]; nd<-X
      off<-if(resp[j]%in%names(object$offset_values)) object$offset_values[[resp[j]]] else NULL
      st<-.mix_opt_settings(f,object$process_values[f$process],off)
      for(nm in names(st$process)) nd[[nm]]<-st$process[[nm]]
      y<-mix_predict(f,nd,new_offset=if(is.null(st$offset)) NULL else rep(st$offset,nrow(nd)))$.prediction
      s<-object$settings[[resp[j]]]
      D[,j]<-.mix_desirability(y,object$goals[resp[j]],s$low,s$high,s$target,s$weight %||% 1,s$weight_low %||% (s$weight %||% 1),s$weight_high %||% (s$weight %||% 1))
    }
    return(.mix_multi_geomean(D,object$response_weights))
  }
  if(!inherits(object,"mix_fit")||quantity=="desirability") .mix_stop("Use a mix_fit for response/mean uncertainty or mix_multiopt for desirability.")
  st<-.mix_opt_settings(object,process_values,offset_value); nd<-X
  for(nm in names(st$process)) nd[[nm]]<-st$process[[nm]]
  p<-mix_predict(object,nd,interval=if(quantity=="response") "none" else "confidence",new_offset=if(is.null(st$offset)) NULL else rep(st$offset,nrow(nd)))
  switch(quantity,response=p$.prediction,mean_se=p$.se_link,prediction_variance=p$.se_link^2)
}

#' Build explicit spatial meshes for mixture response visualization
#' @param object A mix_fit or mix_multiopt object.
#' @param quantity Response, link-scale mean SE/variance, or nominal desirability.
#' @param resolution Triangular mesh resolution per fan triangle.
#' @param subdivisions Number of midpoint refinements (0 to 3) in tetrahedral meshes.
#' @param fixed Named fixed proportions leaving exactly three free components.
#' @param process_values,offset_value Fixed settings for single-response prediction.
#' @return A mix_spatial_mesh with original compositions, Cartesian coordinates, values and connectivity.
#' @details Convex polytope regions only. Ternary heights use the chosen scalar; tetrahedral positions use regular barycentric coordinates. Nominal desirability does not encode hard response or budget feasibility. Slices rescale the remaining three proportions only for display, never for fitting.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' mix_spatial_mesh(f, resolution = 3)$nodes
#' @export
mix_spatial_mesh <- function(object,quantity=c("response","mean_se","prediction_variance","desirability"),resolution=12L,subdivisions=1L,fixed=NULL,process_values=NULL,offset_value=NULL) {
  quantity<-match.arg(quantity); spec<-object$spec
  if(!inherits(spec,"mix_spec")||!identical(spec$region$type,"polytope")) .mix_stop("Spatial meshes require a convex polytope mixture specification.")
  sub<-if(is.null(fixed)) spec else .mix_slice_spec(spec,fixed)
  if(!sub$q%in%c(3L,4L)) .mix_stop("Use three or four components, or fix components to leave three free.")
  m<-if(sub$q==3L) .mix_ternary_mesh(sub,resolution) else .mix_volume_mesh(sub,subdivisions)
  X<-m$nodes
  for(nm in names(fixed)) X[[nm]]<-fixed[[nm]]
  X<-X[spec$components]
  if(any(!apply(X,1,.mix_feasible,spec=spec))) .mix_stop("Spatial mesh contains infeasible nodes.")
  z<-.mix_spatial_values(object,X,quantity,process_values,offset_value)
  if(length(z)!=nrow(X)||any(!is.finite(z))) .mix_stop("Spatial mesh contains nonfinite or missing predictions.")
  xyz<-if(sub$q==3L) cbind(as.matrix(.mix_barycentric_xy(m$nodes)),z) else .mix_tetra_xyz(X,spec$total)
  colnames(xyz)<-c("x","y","z")
  structure(list(nodes=X,xyz=xyz,values=z,faces=m$faces,cells=m$cells,boundary=m$boundary,spec=spec,display_spec=sub,fixed=fixed,process_values=if(inherits(object,"mix_multiopt")) object$process_values else .mix_opt_settings(object,process_values,offset_value)$process,offset_values=if(inherits(object,"mix_multiopt")) object$offset_values else offset_value,quantity=quantity,geometry=if(sub$q==3L) "surface" else "volume"),class="mix_spatial_mesh")
}

#' Extract a piecewise-linear isosurface inside a tetrahedral mixture mesh
#' @param mesh A volumetric mix_spatial_mesh object.
#' @param iso_level Finite scalar level strictly between the mesh extrema.
#' @return A mix_spatial_mesh containing triangles, interpolated compositions and plateau diagnostics.
#' @details Marching tetrahedra; constant-level cells are omitted because their level set has positive volume. Coincident triangles are deduplicated for rendering. Approximate for nonlinear predictions.
#' @examples
#' sp <- mix_spec(c("A", "B", "C", "D"))
#' d <- mix_design(sp, "simplex_lattice", degree = 2)$data
#' d$y <- d$D
#' f <- mix_fit("y", d, sp, model = "scheffe_linear")
#' m <- mix_spatial_mesh(f, subdivisions = 1)
#' mix_isosurface(m, .35)$nodes
#' @export
mix_isosurface <- function(mesh,iso_level) {
  if(!inherits(mesh,"mix_spatial_mesh")||mesh$geometry!="volume") .mix_stop("A volumetric spatial mesh is required.")
  if(!is.numeric(iso_level)||length(iso_level)!=1L||!is.finite(iso_level)||iso_level<=min(mesh$values)||iso_level>=max(mesh$values)) .mix_stop("iso_level must be strictly inside the finite scalar range.")
  E<-utils::combn(4L,2L); X<-as.matrix(mesh$nodes); out<-list(); plateau<-0L
  for(i in seq_len(nrow(mesh$cells))) {
    ids<-mesh$cells[i,]; v<-mesh$values[ids]; W<-X[ids,,drop=FALSE]
    if(all(v==iso_level)) {plateau<-plateau+1L; next}
    if(min(v)>iso_level||max(v)<iso_level) next
    P<-W[v==iso_level,,drop=FALSE]
    for(k in seq_len(ncol(E))) {
      a<-E[1,k]; b<-E[2,k]
      if((v[a]<iso_level&&v[b]>iso_level)||(v[a]>iso_level&&v[b]<iso_level)) P<-rbind(P,W[a,]+(iso_level-v[a])/(v[b]-v[a])*(W[b,]-W[a,]))
    }
    P<-unique(P); if(nrow(P)<3L) next
    Q<-.mix_tetra_xyz(P,mesh$spec$total); C<-sweep(Q,2,colMeans(Q),"-"); S<-svd(C,nu=0,nv=2)
    if(S$d[2L]<=.Machine$double.eps*64) next
    UV<-C%*%S$v; idx<-grDevices::chull(UV[,1],UV[,2]); P<-P[idx,,drop=FALSE]
    if(nrow(P)<3L) next
    for(j in 2:(nrow(P)-1L)) out[[length(out)+1L]]<-P[c(1,j,j+1L),,drop=FALSE]
  }
  if(!length(out)) .mix_stop("No nondegenerate isosurface triangles found at this level.")
  key<-vapply(out,function(P) paste(sort(apply(round(P/mesh$spec$total,12),1,paste,collapse=",")),collapse=";"),character(1)); out<-out[!duplicated(key)]
  X<-as.data.frame(do.call(rbind,out),check.names=FALSE); names(X)<-mesh$spec$components
  mesh$nodes<-X; mesh$xyz<-.mix_tetra_xyz(X,mesh$spec$total); colnames(mesh$xyz)<-c("x","y","z")
  mesh$values<-rep(iso_level,nrow(X)); mesh$faces<-matrix(seq_len(nrow(X)),ncol=3,byrow=TRUE); mesh$cells<-NULL
  mesh$geometry<-"isosurface"; mesh$iso_level<-iso_level; mesh$plateau_cells<-plateau; mesh
}

.mix_spatial_render <- function(mesh,engine,views,azimuth,elevation,wireframe,language,main=NULL) {
  if(mesh$geometry=="volume") .mix_stop("Use tetrahedron_points for a volume, or extract an isosurface.")
  P<-mesh$xyz; F<-mesh$faces; z<-mesh$values
  lab<-switch(mesh$quantity,response=if(language=="pt") "Resposta prevista" else "Predicted response",mean_se=if(language=="pt") "EP (escala do preditor linear)" else "SE (linear predictor scale)",prediction_variance=if(language=="pt") "Vari\u00e2ncia (escala do preditor linear)" else "Variance (linear predictor scale)",desirability=if(language=="pt") "Desejabilidade nominal" else "Nominal desirability")
  if(length(mesh$fixed)) lab<-paste(lab,paste(names(mesh$fixed),signif(mesh$fixed,5),sep="=",collapse="; "),sep=" | ")
  if(mesh$geometry=="isosurface") lab<-paste(lab,"=",signif(mesh$iso_level,5))
  lab <- main %||% lab
  if(engine=="plotly") {
    if(!requireNamespace("plotly",quietly=TRUE)) .mix_stop("Package 'plotly' is required.")
    if(wireframe) {
      edges<-rbind(F[,c(1,2),drop=FALSE],F[,c(2,3),drop=FALSE],F[,c(3,1),drop=FALSE]); ids<-as.vector(t(cbind(edges,NA_integer_)))
      p<-plotly::plot_ly(x=P[ids,1],y=P[ids,2],z=P[ids,3],type="scatter3d",mode="lines",line=list(color="#333333"),showlegend=FALSE)
    } else p<-plotly::plot_ly(x=P[,1],y=P[,2],z=P[,3],i=F[,1]-1L,j=F[,2]-1L,k=F[,3]-1L,type="mesh3d",intensity=z,colorscale="Viridis",text=apply(mesh$nodes,1,function(x)paste(names(x),signif(x,5),collapse="; ")),hoverinfo="text",showscale=mesh$geometry=="surface")
    return(plotly::layout(p,title=lab,scene=list(aspectmode=if(mesh$geometry=="surface") "cube" else "data",xaxis=list(title="x"),yaxis=list(title="y"),zaxis=list(title=if(mesh$geometry=="surface") lab else "z"))))
  }
  views<-.mix_count(views,"views",1L,6L)
  if(!is.numeric(azimuth)||!length(azimuth)||any(!is.finite(azimuth))||length(elevation)!=1L||!is.finite(elevation)) .mix_stop("Invalid viewing angles.")
  azimuth<-rep(azimuth,length.out=views); old<-graphics::par(no.readonly=TRUE); on.exit(graphics::par(old),add=TRUE)
  if(views>1L) graphics::par(mfrow=c(views,1L)); graphics::par(mar=c(1,1,3,1))
  # Vertical scaling for response surfaces only; tetrahedral geometry remains isometric.
  W<-P; if(mesh$geometry=="surface") W[,3]<-(z-min(z))/max(diff(range(z)),.Machine$double.eps)
  pal<-grDevices::hcl.colors(100,"Viridis"); val<-rowMeans(matrix(z[F],ncol=3)); rg<-range(z); ci<-if(diff(rg)==0) rep(50L,length(val)) else 1L+floor(99*(val-rg[1])/diff(rg))
  for(a in azimuth) {
    az<-a*pi/180; el<-elevation*pi/180; x<-cos(az)*W[,1]-sin(az)*W[,2]; y<-sin(az)*W[,1]+cos(az)*W[,2]; yp<-cos(el)*y-sin(el)*W[,3]; depth<-sin(el)*y+cos(el)*W[,3]
    V<-if(mesh$geometry=="surface") rbind(c(0,0,0),c(1,0,0),c(.5,sqrt(3)/2,0)) else .mix_tetra_xyz(diag(mesh$spec$total,4L),mesh$spec$total)
    vx<-cos(az)*V[,1]-sin(az)*V[,2]; vy<-cos(el)*(sin(az)*V[,1]+cos(az)*V[,2])-sin(el)*V[,3]
    graphics::plot(x,yp,type="n",axes=FALSE,xlab="",ylab="",asp=1,main=lab,xlim=range(c(x,vx)),ylim=range(c(yp,vy)))
    E<-utils::combn(nrow(V),2L)
    for(e in seq_len(ncol(E))) graphics::segments(vx[E[1,e]],vy[E[1,e]],vx[E[2,e]],vy[E[2,e]],col="grey75",lty=2)
    for(i in order(rowMeans(matrix(depth[F],ncol=3)))) graphics::polygon(x[F[i,]],yp[F[i,]],col=if(wireframe) NA else pal[ci[i]],border=if(wireframe) "grey30" else NA)
    graphics::text(vx,vy,mesh$display_spec$components,pos=3,cex=.7,xpd=NA)
    if(mesh$geometry=="surface" && !wireframe && diff(rg)>0) graphics::legend("topright",legend=signif(seq(rg[1],rg[2],length.out=5),4),fill=pal[c(1,26,51,76,100)],border=NA,bty="n",cex=.65)
    if(mesh$geometry=="surface") graphics::mtext(paste(if(language=="pt") "Amplitude vertical:" else "Vertical range:",paste(signif(rg,5),collapse=" to ")),side=3,line=0,cex=.7)
  }
  invisible(mesh)
}

.mix_tetra_points <- function(mesh,engine,language,azimuth,elevation) {
  if(mesh$geometry!="volume") .mix_stop("tetrahedron_points requires a volume mesh.")
  ids<-which(!duplicated(mesh$nodes)); P<-mesh$xyz[ids,,drop=FALSE]; z<-mesh$values[ids]
  lab<-paste(if(language=="pt") "Pontos tetra\u00e9dricos:" else "Tetrahedral points:",mesh$quantity)
  if(engine=="plotly") {
    if(!requireNamespace("plotly",quietly=TRUE)) .mix_stop("Package 'plotly' is required.")
    p<-plotly::plot_ly(x=P[,1],y=P[,2],z=P[,3],type="scatter3d",mode="markers",marker=list(color=z,colorscale="Viridis",showscale=TRUE,size=2),text=apply(mesh$nodes[ids,,drop=FALSE],1,function(x)paste(names(x),signif(x,5),collapse="; ")),hoverinfo="text")
    return(plotly::layout(p,title=lab,scene=list(aspectmode="data")))
  }
  if(!is.numeric(azimuth)||!length(azimuth)||any(!is.finite(azimuth))||length(elevation)!=1L||!is.finite(elevation)) .mix_stop("Invalid viewing angles.")
  az<-azimuth[1]*pi/180; el<-elevation*pi/180
  project<-function(W) {x<-cos(az)*W[,1]-sin(az)*W[,2]; y<-sin(az)*W[,1]+cos(az)*W[,2]; cbind(x,cos(el)*y-sin(el)*W[,3],sin(el)*y+cos(el)*W[,3])}
  Q<-project(P); V<-project(.mix_tetra_xyz(diag(mesh$spec$total,4L),mesh$spec$total)); E<-utils::combn(4,2)
  r<-range(z); pal<-grDevices::hcl.colors(100,"Viridis"); ci<-if(diff(r)==0) rep(50L,length(z)) else 1L+floor(99*(z-r[1])/diff(r))
  graphics::plot(Q[,1],Q[,2],type="n",axes=FALSE,xlab="",ylab="",asp=1,main=lab,xlim=range(V[,1]),ylim=range(V[,2]))
  for(i in seq_len(ncol(E))) graphics::segments(V[E[1,i],1],V[E[1,i],2],V[E[2,i],1],V[E[2,i],2],col="grey70")
  o<-order(Q[,3]); graphics::points(Q[o,1],Q[o,2],col=pal[ci[o]],pch=16,cex=.5)
  graphics::text(V[,1],V[,2],mesh$spec$components,pos=3,cex=.8,xpd=NA)
  if(diff(r)>0) graphics::legend("topright",legend=signif(seq(r[1],r[2],length.out=5),4),fill=pal[c(1,26,51,76,100)],border=NA,bty="n",cex=.65)
  graphics::mtext(paste(if(language=="pt") "Amplitude:" else "Range:",paste(signif(r,5),collapse=" to ")),side=1,line=1,cex=.8)
  invisible(mesh)
}

.mix_slice_gg <- function(mesh,language,bins) {
  if(mesh$geometry!="surface"||!length(mesh$fixed)) .mix_stop("Supply a triangular slice with fixed components.")
  bins<-.mix_count(bins,"bins",2L,50L); z<-mesh$values; r<-range(z)
  cuts<-if(diff(r)==0) r[1]+c(-1,1)*max(1,abs(r[1]))*1e-8 else seq(r[1],r[2],length.out=bins+1L)
  d<-.mix_ternary_layers(as.data.frame(mesh$xyz[,1:2,drop=FALSE]),z,mesh$faces,cuts,TRUE)
  labs<-if(diff(r)==0) format(r[1],digits=6) else paste(format(utils::head(cuts,-1),digits=5),format(utils::tail(cuts,-1),digits=5),sep=" - ")
  d$.band<-factor(d$.band,levels=seq_along(labs),labels=labs)
  p<-ggplot2::ggplot()+ggplot2::geom_polygon(data=d,ggplot2::aes(.data$.x,.data$.y,group=.data$.group,fill=.data$.band),colour=NA)+ggplot2::scale_fill_viridis_d(name=mesh$quantity,drop=FALSE)
  .mix_ternary_frame(p,mesh$display_spec,language)+ggplot2::labs(title=if(language=="pt") "Fatia da mistura" else "Mixture slice",subtitle=paste(names(mesh$fixed),signif(mesh$fixed,5),sep="=",collapse="; "),caption=if(language=="pt") "Coordenadas relativas ao total restante; predi\u00e7\u00e3o nas propor\u00e7\u00f5es originais. Interpola\u00e7\u00e3o linear." else "Coordinates relative to remaining total; predictions in original proportions. Linear interpolation.")
}
