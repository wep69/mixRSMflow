# Check the full composition, rather than projecting arbitrary points onto a line.
.mix_binary_support <- function(d,path) {
  cc <- path$spec$components
  if(!is.data.frame(d)||!all(cc%in%names(d))||!nrow(d)) .mix_stop("No composition support available.")
  X <- as.matrix(d[cc]); a <- path$endpoints[1,]; b <- path$endpoints[2,]
  if(!is.numeric(X)||any(!is.finite(X))) .mix_stop("Nonfinite or nonnumeric composition support.")
  w <- if(path$dimension) (X[,path$component]-a[path$component])/(b[path$component]-a[path$component]) else rep(0,nrow(X))
  if(any(abs(X-outer(1-w,a)-outer(w,b))>4*path$spec$tol)||!all(apply(X,1,.mix_feasible,spec=path$spec))) .mix_stop("Support is outside the feasible binary segment.")
  X[,path$component]
}

#' Data for binary optimization and uncertainty graphics
#' @param object An optimum, multiresponse optimum, bootstrap, optimum CI, or conformity result.
#' @param type Binary decision plot type; see mix_plot.
#' @param component Focal component; defaults to the first varying component.
#' @param resolution Evaluation points for nominal single-response curves.
#' @param spec Optional original mix_spec for older bootstrap objects lacking specification metadata.
#' @param response Optional marginal conformity response.
#' @param quantity Conformity or stability column; defaults depend on type.
#' @param include_cost Include cost in Pareto dominance (recomputed on the existing finite feasible support).
#' @return List with path geometry, long plotting data, optional optimum marker, bounds and denominator metadata.
#' @details No refitting or reoptimization. Finite supports are never interpolated. Bootstrap bands are pointwise; optimum draws condition on recorded finite solutions. The Pareto display recomputes dominance on the original finite feasible candidates only. For old bootstrap objects a matching original specification is required. A single fixed process setting is required for bootstrap mean curves.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' op <- mix_optimize(f, method = "grid", grid_resolution = 21, random_candidates = 0)
#' mix_binary_decision_data(op, "binary_optimum")$marker
#' @export
mix_binary_decision_data <- function(object,type,component=NULL,resolution=101L,spec=NULL,response=NULL,quantity=NULL,include_cost=FALSE) {
  types <- c("binary_optimum","binary_cost","binary_near_optimum","binary_bootstrap","binary_optimum_density","binary_desirability","binary_overlay","binary_conformity","binary_pareto","binary_stability")
  type <- match.arg(type,types)
  stored <- object[["spec"]] %||% object[["optimum"]][["spec"]]
  if(!is.logical(include_cost)||length(include_cost)!=1L||is.na(include_cost)) .mix_stop("include_cost must be TRUE or FALSE.")
  if(!is.null(spec)&&!is.null(stored)&&!identical(spec,stored)) .mix_stop("Supplied specification differs from stored specification.")
  sp <- stored %||% spec
  if(!inherits(sp,"mix_spec")) .mix_stop("Supply original mix_spec for this object.")
  path <- .mix_binary_path(sp,resolution,component); cc <- path$component
  dat <- function(x,y,series) data.frame(.x=x,.value=y,.series=rep(series,length(x)),stringsAsFactors=FALSE)
  d <- marker <- NULL; bounds <- NULL; info <- list(); mode <- "points"
  if(inherits(object,"mix_optimum")&&type%in%c("binary_optimum","binary_cost","binary_near_optimum")) {
    z <- mix_binary_data(object$fit,resolution=resolution,component=cc,process_values=object$process_values,offset_value=object$offset_value)
    x <- z$grid$.x; y <- z$grid$.prediction; lim <- object$response_bounds %||% c(-Inf,Inf); tol <- object$response_tol %||% 0
    ok <- y>=lim[1]-tol & y<=lim[2]+tol
    if(type=="binary_cost") {
      if(is.null(object$costs)) .mix_stop("No cost information.")
      y <- drop(as.matrix(z$compositions[sp$components])%*%object$costs[sp$components])*object$amount/sp$total
    } else bounds <- lim[is.finite(lim)]
    d <- dat(x,y,if(type=="binary_cost") "cost" else object$fit$response); d$.feasible <- ok; mode <- "curve"
    marker <- dat(unname(object$composition[cc]),if(type=="binary_cost") object$cost else object$prediction,"optimum")
    if(type=="binary_near_optimum") {
      near <- object$near_optimal; info$near <- dat(.mix_binary_support(near,path),near$.prediction,"near_optimum")
      info$near_tolerance <- object$near_tolerance
    }
    if(object$goal=="target"&&type!="binary_cost") info$target <- object$target
  } else if(inherits(object,"mix_multiopt")&&type%in%c("binary_desirability","binary_overlay","binary_pareto","binary_cost","binary_optimum")) {
    tab <- object$candidate_results; x <- .mix_binary_support(tab,path); resp <- names(object$fits)
    if(type=="binary_desirability") {
      d <- do.call(rbind,c(lapply(resp,function(r) dat(x,tab[[paste0(".d_",r)]],paste0("d: ",r))),list(dat(x,tab$overall_desirability,"Global (D)"))))
      d$.feasible <- rep(tab$feasible,length(resp)+1L); info$probability <- TRUE
    } else if(type=="binary_overlay") {
      labs <- c(paste0("Response: ",resp),"Budget","Minimum desirability","Joint")
      vals <- c(lapply(resp,function(r) tab[[paste0(".pass_",r)]]),list(tab$.budget_pass,tab$.desirability_pass,tab$feasible))
      d <- do.call(rbind,lapply(seq_along(labs),function(i) dat(x,as.integer(vals[[i]]),labs[i])))
      mode <- "overlay"
    } else if(type=="binary_pareto") {
      ids <- which(tab$feasible); if(!length(ids)) .mix_stop("No feasible Pareto candidates.")
      targets <- vapply(object$settings[resp],function(s) s$target %||% NA_real_,numeric(1))
      Z <- .mix_objective_utility(tab[ids,resp,drop=FALSE],object$goals[resp],targets)
      if(isTRUE(include_cost)) {if(any(!is.finite(tab$.cost[ids]))) .mix_stop("No finite costs for Pareto."); Z <- cbind(Z,-tab$.cost[ids])}
      front <- ids[.mix_nondominated(Z)]; d <- dat(x,as.integer(seq_along(x)%in%front),"Pareto"); d$.feasible <- tab$feasible
      mode <- "membership"; info$include_cost <- isTRUE(include_cost)
    } else {
      cost <- type=="binary_cost" || (type=="binary_optimum"&&object$objective=="cost")
      y <- if(cost) tab$.cost else tab$overall_desirability
      if(!any(is.finite(y))) .mix_stop("No finite cost or desirability information.")
      d <- dat(x,y,if(cost) "cost" else "Global"); d$.feasible <- tab$feasible
      marker <- dat(unname(object$composition[cc]),if(cost) object$cost else object$overall,"optimum")
      info$probability <- !cost
    }
  } else if(type=="binary_bootstrap"&&inherits(object,"mix_bootstrap")) {
    nd <- object$newdata; x <- .mix_binary_support(nd,path)
    other <- setdiff(names(nd),sp$components)
    if(length(other)&&any(vapply(nd[other],function(z) length(unique(z))!=1L,logical(1)))) .mix_stop("Bootstrap curves require fixed process settings.")
    if(isFALSE(object$binary_fixed_offset)) .mix_stop("Bootstrap curves require a fixed offset.")
    if(is.null(object$binary_fixed_offset)) info$offset_unverified <- TRUE
    if(anyDuplicated(x)) .mix_stop("Bootstrap curves require distinct composition coordinates.")
    q <- object$intervals[object$intervals$estimand=="mean_prediction",,drop=FALSE]
    idx <- match(as.character(seq_along(x)),q$term)
    if(anyNA(idx)) .mix_stop("Missing bootstrap mean predictions.")
    q <- q[idx,,drop=FALSE]; d <- dat(x,q$estimate,"mean"); d$.lower<-q$lower; d$.upper<-q$upper
    if(!any(is.finite(d$.lower)&is.finite(d$.upper))) .mix_stop("No available bootstrap intervals.")
    mode <- "band"; info$level <- object$level; info$interval <- object$interval; info$successful <- object$successful; info$B <- object$B
  } else if(type=="binary_optimum_density"&&inherits(object,c("mix_optimum_ci","mix_bootstrap","mix_multi_bootstrap","mix_mixed_bootstrap"))) {
    if(inherits(object,"mix_optimum_ci")) mat <- object$cloud else if(inherits(object,"mix_bootstrap")) {
      cn <- paste0("optimum_composition:",sp$components)
      if(!all(cn%in%colnames(object$draws))) .mix_stop("No optimum composition draws.")
      mat <- as.data.frame(object$draws[,cn,drop=FALSE]); names(mat)<-sp$components
    } else mat <- object$optimum_draws
    if(is.null(mat)||!all(sp$components%in%colnames(mat))) .mix_stop("No optimum composition draws.")
    mat <- as.data.frame(mat[,sp$components,drop=FALSE]); mat <- mat[apply(as.matrix(mat),1,function(v) all(is.finite(v))),,drop=FALSE]
    if(!nrow(mat)) .mix_stop("No finite optimum draws.")
    vals <- .mix_binary_support(mat,path)
    vals <- vals[is.finite(vals)]; if(!length(vals)) .mix_stop("No finite optimum draws.")
    lim <- range(path$endpoints[,cc]); if(any(vals<lim[1]-sp$tol|vals>lim[2]+sp$tol)) .mix_stop("Optimum draws outside feasible bounds.")
    d <- dat(vals,rep(1,length(vals)),"optimum_draw"); mode <- "distribution"
    info$B <- object$B; info$successful <- length(vals); info$boundary_count <- sum(abs(vals-lim[1])<=sp$tol|abs(vals-lim[2])<=sp$tol)
  } else if(type%in%c("binary_conformity","binary_stability")&&inherits(object,"mix_conformity")) {
    tab <- object$map; x <- .mix_binary_support(tab,path)
    allowed <- if(type=="binary_conformity") c("mean_probability","future_probability") else c("feasible_frequency","near_optimum_frequency","near_given_feasible_rep","pareto_frequency","pareto_given_feasible_rep","optimum_frequency")
    q <- match.arg(quantity %||% if(type=="binary_conformity") paste0(object$diagnostics$type,"_probability") else "optimum_frequency",allowed)
    if(!is.null(response)) {
      if(type!="binary_conformity"||length(response)!=1L||!response%in%object$marginal$response) .mix_stop("Invalid marginal response.")
      a <- object$marginal[object$marginal$response==response,,drop=FALSE]; y <- a[[q]][match(tab$candidate_id,a$candidate_id)]
    } else y <- tab[[q]]
    d <- dat(x,y,q); info$probability <- TRUE; info$quantity <- q; info$response <- response
    info$denominator <- if(q%in%c("near_given_feasible_rep","pareto_given_feasible_rep")) object$diagnostics$feasible_replicates else object$diagnostics$evaluated
    if(type=="binary_conformity"&&is.null(response)&&q==paste0(object$diagnostics$type,"_probability")) {
      info$threshold <- object$diagnostics$min_probability; sel <- tab$candidate_id%in%object$risk_selected$candidate_id
      if(any(sel)) marker <- dat(x[sel],y[sel],"risk_selected")
    }
  } else if(type=="binary_stability"&&inherits(object,c("mix_multi_bootstrap","mix_mixed_bootstrap"))) {
    x <- .mix_binary_support(object$candidates,path); other <- setdiff(names(object$candidates),sp$components)
    if(anyDuplicated(x)||(length(other)&&any(vapply(object$candidates[other],function(z) length(unique(z))!=1L,logical(1))))) .mix_stop("Selection frequencies require a single fixed process setting and distinct composition coordinates.")
    q <- match.arg(quantity %||% "frequency_attempted",c("frequency_attempted","frequency_conditional"))
    s <- object$selection; if(is.null(s)||!q%in%names(s)) .mix_stop("No recorded selection frequencies.")
    y <- s[[q]][match(seq_along(x),s$candidate_id)]
    d <- dat(x,y,q); info$probability <- TRUE; info$quantity <- q; info$denominator <- if(q=="frequency_attempted") object$B else object$feasible
  } else .mix_stop("Unsupported object for this binary decision plot.")
  if(is.null(d)||!nrow(d)||!any(is.finite(d$.value))) .mix_stop("Requested quantity unavailable.")
  d <- d[order(d$.series,d$.x),,drop=FALSE]; rownames(d)<-NULL
  list(path=path,data=d,marker=marker,bounds=bounds,info=info,mode=mode,type=type)
}

.mix_binary_decision_plot <- function(object,type,resolution,extra,language) {
  tr <- function(en,pt) if(language=="pt") pt else en
  a <- mix_binary_decision_data(object,type,component=extra$component,resolution=resolution,spec=extra$spec,response=extra$response,quantity=extra$quantity,include_cost=extra$include_cost %||% FALSE)
  d<-a$data; info<-a$info; mode<-a$mode; path<-a$path; p<-ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.value)); cap<-NULL
  if(mode=="distribution") {
    distribution <- match.arg(extra$distribution %||% "histogram",c("histogram","ecdf"))
    p <- if(distribution=="ecdf") ggplot2::ggplot(d,ggplot2::aes(.data$.x))+ggplot2::stat_ecdf(geom="step",colour="#0072B2")+ggplot2::labs(y=tr("Empirical cumulative frequency","Frequ\u00eancia acumulada emp\u00edrica")) else ggplot2::ggplot(d,ggplot2::aes(.data$.x))+ggplot2::geom_histogram(bins=.mix_count(extra$bins %||% 20L,"bins",1L,200L),fill="#0072B2",colour="white")+ggplot2::labs(y=tr("Count","Contagem"))
    p<-p+ggplot2::geom_rug(data=d,ggplot2::aes(x=.data$.x),inherit.aes=FALSE,alpha=.2)
    cap<-paste(info$successful,"/",info$B,tr("finite optima; boundary count:","\u00f3timos finitos; contagem na fronteira:"),info$boundary_count)
  } else if(mode=="overlay") {
    d$.status<-factor(d$.value,levels=0:1,labels=c(tr("Fails","N\u00e3o atende"),tr("Passes","Atende")))
    p<-ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.series,colour=.data$.status,shape=.data$.status))+ggplot2::geom_point(size=2)+ggplot2::scale_colour_manual(values=c("#D55E00","#0072B2"),drop=FALSE)+ggplot2::labs(y=NULL,colour=NULL,shape=NULL)
  } else if(mode=="membership") {
    d$.status<-factor(ifelse(!d$.feasible,0,ifelse(d$.value==1,2,1)),levels=0:2,labels=c(tr("Infeasible","Invi\u00e1vel"),tr("Dominated","Dominada"),tr("Non-dominated","N\u00e3o dominada")))
    p<-ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.status,colour=.data$.status))+ggplot2::geom_point(size=2)+ggplot2::scale_colour_manual(values=c("#999999","#D55E00","#0072B2"),drop=FALSE)+ggplot2::labs(y=NULL,colour=NULL)
  } else if(mode=="band") {
    # Pointwise limits, not a simultaneous envelope; preserve gaps as NA.
    if(nrow(d)>1L) p<-p+ggplot2::geom_ribbon(ggplot2::aes(ymin=.data$.lower,ymax=.data$.upper),fill="#0072B2",alpha=.18,na.rm=TRUE)+ggplot2::geom_line(colour="#0072B2") else p<-p+ggplot2::geom_linerange(ggplot2::aes(ymin=.data$.lower,ymax=.data$.upper),colour="#0072B2")
    p<-p+ggplot2::geom_point(colour="#0072B2",size=1)+ggplot2::labs(y=tr("Mean prediction","Predi\u00e7\u00e3o da m\u00e9dia"))
    cap<-paste(100*info$level,"%",info$interval,tr("pointwise intervals; connecting evaluated nodes is graphical only;","intervalos pontuais; conex\u00e3o dos pontos apenas gr\u00e1fica;"),info$successful,"/",info$B)
    if(isTRUE(info$offset_unverified)) cap<-paste(cap,tr("Legacy offset setting unverified.","Offset do objeto antigo n\u00e3o verificado."))
  } else {
    if(mode=="curve"&&nrow(d)>1L) p<-p+ggplot2::geom_line(colour="grey55")
    if(length(unique(d$.series))>1L) p<-p+ggplot2::geom_point(ggplot2::aes(colour=.data$.series,shape=.data$.feasible))+ggplot2::labs(colour=NULL,shape=tr("Feasible","Vi\u00e1vel")) else if(".feasible"%in%names(d)) p<-p+ggplot2::geom_point(ggplot2::aes(colour=.data$.feasible,shape=.data$.feasible))+ggplot2::scale_colour_manual(values=c("FALSE"="#999999","TRUE"="#0072B2"))+ggplot2::labs(colour=tr("Feasible","Vi\u00e1vel"),shape=tr("Feasible","Vi\u00e1vel")) else p<-p+ggplot2::geom_point(colour="#0072B2")
    if(!is.null(a$marker)) p<-p+ggplot2::geom_point(data=a$marker,ggplot2::aes(.data$.x,.data$.value),inherit.aes=FALSE,shape=8,size=4,colour="#D55E00")
    if(length(a$bounds)) p<-p+ggplot2::geom_hline(yintercept=a$bounds,linetype=2,colour="grey35")
    if(!is.null(info$target)) p<-p+ggplot2::geom_hline(yintercept=info$target,linetype=3)
    if(!is.null(info$near)) p<-p+ggplot2::geom_point(data=info$near,ggplot2::aes(.data$.x,.data$.value),inherit.aes=FALSE,shape=21,fill="#009E73",colour="black",size=2.5)
    if(!is.null(info$threshold)) p<-p+ggplot2::geom_hline(yintercept=info$threshold,linetype=2)
    if(isTRUE(info$probability)) p<-p+ggplot2::scale_y_continuous(limits=c(0,1))
    yl <- if(type=="binary_desirability") tr("Desirability","Desejabilidade") else if(type=="binary_conformity") tr("Conformity probability","Probabilidade de conformidade") else if(type=="binary_stability") tr("Bootstrap frequency","Frequ\u00eancia bootstrap") else unique(d$.series)[1L]
    if(yl=="cost") yl<-tr("Total cost","Custo total")
    p<-p+ggplot2::labs(y=yl)
  }
  if(mode%in%c("points","overlay","membership")) cap<-tr("Evaluated candidates only; no interpolation.","Apenas candidatos avaliados; sem interpola\u00e7\u00e3o.")
  if(mode=="curve") cap<-tr("Nominal curve; feasibility evaluated at points. Star: stored optimum.","Curva nominal; viabilidade avaliada nos pontos. Estrela: \u00f3timo armazenado.")
  if(!is.null(info$near)) cap<-paste(cap,tr("Green circles: stored near-optima, not a continuous region.","C\u00edrculos verdes: solu\u00e7\u00f5es quase \u00f3timas armazenadas, n\u00e3o regi\u00e3o cont\u00ednua."))
  if(!is.null(info$denominator)) cap<-paste(cap,tr("Denominator:","Denominador:"),info$denominator)
  if(type=="binary_conformity") cap<-paste(cap,if(info$quantity=="mean_probability") tr("Mean conformity.","Conformidade da m\u00e9dia.") else tr("Future observation conformity.","Conformidade de futura observa\u00e7\u00e3o."),if(is.null(info$response)) tr("Joint.","Conjunta.") else paste(tr("Marginal:","Marginal:"),info$response))
  if(type=="binary_stability") cap<-paste(cap,info$quantity)
  if(mode=="membership") cap<-paste(cap,if(isTRUE(info$include_cost)) tr("Cost included.","Custo inclu\u00eddo.") else tr("Response objectives only.","Somente objetivos de resposta."))
  if(!is.null(a$marker)&&mode=="points") cap<-paste(cap,tr("Star: stored selection.","Estrela: sele\u00e7\u00e3o armazenada."))
  unit<-if(path$spec$total==100&&identical(path$spec$units,"proportion")) "%" else if(language=="pt"&&identical(path$spec$units,"proportion")) "propor\u00e7\u00e3o" else path$spec$units
  lab<-function(nm) paste0(nm," (",unit,")"); sec<-ggplot2::waiver(); lim<-range(path$endpoints[,path$component])
  if(length(path$other)&&!identical(extra$secondary_axis,FALSE)) {total_free<-path$free_total; sec<-ggplot2::sec_axis(~total_free-.,name=lab(path$other))}
  p+mix_graphics_theme()+ggplot2::scale_x_continuous(name=lab(path$component),sec.axis=sec)+ggplot2::coord_cartesian(xlim=if(diff(lim)>0) lim else NULL)+ggplot2::labs(caption=cap)
}
