.mix_open_device <- function(file,width=7,height=6,dpi=300) {
  if(is.null(file))return(FALSE)
  ext<-tolower(tools::file_ext(file))
  if(ext=="pdf") grDevices::pdf(file,width=width,height=height,useDingbats=FALSE)
  else if(ext=="svg") grDevices::svg(file,width=width,height=height)
  else if(ext=="png") grDevices::png(file,width=width*dpi,height=height*dpi,res=dpi)
  else if(ext%in%c("tif","tiff")) grDevices::tiff(file,width=width*dpi,height=height*dpi,res=dpi,compression="lzw")
  else .mix_stop("Unsupported graphics extension: ",ext)
  TRUE
}

.mix_ternary_gg <- function(fit,type,resolution=40L,level=0.95,...) {
  .mix_ternary_plot_mesh(fit,type,resolution,level,...)
}

.mix_design_gg <- function(dat,spec,language="en",show_region=TRUE) {
  if(!requireNamespace("ggplot2",quietly=TRUE)).mix_stop("Package 'ggplot2' is required.")
  if(spec$q==3L) {
    df <- .mix_barycentric_xy(dat[spec$components]); p <- ggplot2::ggplot()
    p <- .mix_ternary_frame(p,spec,language,show_region)
    p + ggplot2::geom_point(data=df,ggplot2::aes(.data$.x,.data$.y),shape=21,fill="#0072B2",colour="black")
  } else {
    long<-data.frame(run=rep(seq_len(nrow(dat)),each=spec$q),component=factor(rep(spec$components,nrow(dat)),levels=spec$components),value=as.vector(t(as.matrix(dat[spec$components]))))
    ggplot2::ggplot(long,ggplot2::aes(.data$component,.data$value,group=.data$run))+ggplot2::geom_line(alpha=.35)+ggplot2::geom_point(size=.8)+ggplot2::labs(y=spec$units,x=NULL)+ggplot2::theme_minimal()
  }
}

#' Unified static and interactive plotting for mixture workflows
#'
#' @param object A `mix_fit`, `mix_design`, `mix_design_evaluation`, `mix_optimum`,
#'   `mix_optimum_ci`, `mix_effect`, `mix_bootstrap`, `mix_trace_bootstrap`, `mix_conformity`, `mix_spatial_mesh`, `mix_biplot`, `mix_effect_biplot`, or `mix_multiopt` object.
#' @param type Plot type. Common choices include `design`, `surface3d`, `wireframe`, `tetrahedron_points`,
#'   `isosurface`, `slice3d`, `slice_ternary`,
#'   `ternary_contour`, `ternary_filled`, `ternary_points`, `heatmap`, `residuals`, `qq`,
#'   `leverage`, `fds`, `vdg`, `component_trace`, `optimum`, `optimum_ci`,
#'   `desirability`, `overlay`, `pareto`, `bootstrap_coefficients`, and `bootstrap_trace`.
#'   Binary types: `binary_design`, `binary_response`, `binary_confidence`, `binary_prediction`,
#'   `binary_blending`, `binary_comparison`, `binary_mean_se`, `binary_variance`,
#'   `binary_residuals`, `binary_effect`. Comparison takes a named list of fits.
#'   Binary decision types: `binary_optimum`, `binary_cost`, `binary_near_optimum`,
#'   `binary_bootstrap`, `binary_optimum_density`, `binary_desirability`, `binary_overlay`,
#'   `binary_conformity`, `binary_pareto`, `binary_stability`. See [mix_binary_decision_data()].
#'   Binary process types: `binary_process_contour`, `binary_process_surface`, `binary_process_wireframe`, `binary_process_profiles`, `binary_amount_surface`, `binary_process_overlay`, `binary_process_desirability`, `binary_process_uncertainty`. See [mix_binary_process_data()].
#' @param engine `ggplot2`, `base`, or `plotly`.
#' @param resolution Surface/grid resolution.
#' @param views Number of views for Cornell-style static 3D wireframes.
#' @param file Optional PDF/SVG/PNG/TIFF or interactive HTML output path. Base 3D PDF/SVG output is vector.
#' @param width,height Device size in inches.
#' @param dpi Raster resolution.
#' @param ... Additional plotting arguments. For HTML export, `selfcontained` defaults to FALSE. Spatial options: `quantity`, `fixed`,
#'   `subdivisions`, `iso_level`, `azimuth`, `elevation`, `wireframe`, `main`.
#'   For trace bootstrap objects,
#'   Ternary options: `language` (en or pt), `bins`, `level`, `process_values`,
#'   `offset_value`, `show_design`, and `show_region` for design maps.
#'   `mean_se` and `prediction_variance` show uncertainty on the linear predictor scale.
#'   Binary options: `component`, `reference` (focal value), `secondary_axis`, `show_design`,
#'   `process_values`, `offset_value`, `level`, `language`. See [mix_binary_data()].
#'   Binary process options: `process`, `process_range`, `process_levels`, `process_resolution`, `process_values`, `quantity`, `offset_value`.
#'   Decision options: `spec` (legacy bootstrap), `response`, `quantity`, `include_cost`,
#'   `distribution` (histogram or ecdf), `bins`. See [mix_binary_decision_data()].
#'   `estimand` (effect or mean), `band` (simultaneous or pointwise), and optional
#'   `component` names. For conformity maps, use `response` for marginal probabilities or uncertainty; types include `mean_probability`, `future_probability`, `mean_se`, `future_sd`, `near_optimum_frequency` and `pareto_frequency`.
#' @return A plot object when applicable, otherwise the plotted data invisibly.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 2, seed = 25)
#' fit <- mix_fit("response", d, sp)
#' mix_plot(fit, type = "ternary_contour", resolution = 15)
#' @export
mix_plot <- function(object,type=NULL,engine=c("ggplot2","base","plotly"),resolution=30L,views=2L,
                     file=NULL,width=7,height=6,dpi=300,...) {
  extra <- list(...); language <- match.arg(extra$language %||% "en",c("en","pt")); engine<-match.arg(engine)
  if(engine=="plotly"&&!is.null(file)) {
    if(tolower(tools::file_ext(file))!="html") .mix_stop("Interactive plots require HTML export.")
    widget <- mix_plot(object,type=type,engine=engine,resolution=resolution,views=views,...)
    mix_export_plot(widget,file,selfcontained=extra$selfcontained %||% FALSE); return(widget)
  }
  if(inherits(object,"mix_effect_biplot") || inherits(object,"mix_biplot")) {
    if(is.null(object$plot)) .mix_stop("Construct the biplot with plot=TRUE first.")
    if(engine=="base") .mix_stop("Biplots use ggplot2 or plotly.")
    p<-if(engine=="plotly") mix_interactive(object$plot) else object$plot
    if(!is.null(file)) mix_export_plot(p,file,width,height,dpi)
    return(p)
  }
  process_types <- c("binary_process_contour","binary_process_surface","binary_process_wireframe","binary_process_profiles","binary_amount_surface","binary_process_overlay","binary_process_desirability","binary_process_uncertainty")
  if(!is.null(type)&&type%in%process_types) return(.mix_binary_process_plot(object,type,resolution,extra,language,engine,views,file,width,height,dpi))
  binary_types <- c("binary_design","binary_response","binary_confidence","binary_prediction","binary_blending","binary_comparison","binary_mean_se","binary_variance","binary_residuals","binary_effect")
  if(inherits(object,"mix_fit") && .mix_binary_auto(object$spec)) {
    if(is.null(type)) type <- "binary_response"
    if(type=="mean_se") type <- "binary_mean_se"
    if(type=="prediction_variance") type <- "binary_variance"
  }
  if(inherits(object,"mix_design") && .mix_binary_auto(object$spec) && (is.null(type)||type=="design")) type <- "binary_design"
  if(!is.null(type)&&type%in%binary_types) {
    if(engine=="base") .mix_stop("Binary plots use ggplot2 or plotly.")
    p <- .mix_binary_plot(object,type,resolution,extra,language)
    if(engine=="plotly") p <- mix_interactive(p)
    if(!is.null(file)) mix_export_plot(p,file,width,height,dpi)
    return(p)
  }
  decision_types <- c("binary_optimum","binary_cost","binary_near_optimum","binary_bootstrap","binary_optimum_density","binary_desirability","binary_overlay","binary_conformity","binary_pareto","binary_stability")
  decision_spec <- if(inherits(object,c("mix_optimum","mix_optimum_ci","mix_multiopt","mix_conformity","mix_bootstrap","mix_multi_bootstrap","mix_mixed_bootstrap"))) object[["spec"]] %||% object[["optimum"]][["spec"]] %||% extra$spec else NULL
  if(!is.null(decision_spec)&&.mix_binary_auto(decision_spec)) {
    if(inherits(object,"mix_optimum")&&(is.null(type)||type=="optimum")) type<-"binary_optimum"
    if(inherits(object,"mix_optimum_ci")&&(is.null(type)||type=="optimum_ci")) type<-"binary_optimum_density"
    if(inherits(object,"mix_multiopt")) {
      if(is.null(type)) type<-"binary_desirability"
      if(type%in%c("desirability","overlay")) type<-paste0("binary_",type)
    }
    if(inherits(object,"mix_conformity")) {
      if(is.null(type)) type<-"binary_conformity"
      if(type%in%c("mean_probability","future_probability")) {extra$quantity<-type;type<-"binary_conformity"}
      if(type%in%c("feasible_frequency","near_optimum_frequency","near_given_feasible_rep","pareto_frequency","pareto_given_feasible_rep","optimum_frequency")) {extra$quantity<-type;type<-"binary_stability"}
    }
    if(inherits(object,"mix_bootstrap")&&identical(type,"bootstrap_trace")) type<-"binary_bootstrap"
  }
  if(!is.null(type)&&type%in%decision_types) {
    if(engine=="base") .mix_stop("Binary decision plots use ggplot2 or plotly.")
    p <- .mix_binary_decision_plot(object,type,resolution,extra,language)
    if(engine=="plotly") p <- mix_interactive(p)
    if(!is.null(file)) mix_export_plot(p,file,width,height,dpi)
    return(p)
  }
  opened<-.mix_open_device(file,width,height,dpi);if(opened)on.exit(grDevices::dev.off(),add=TRUE)
  if(inherits(object,"mix_spatial_mesh") || (!is.null(type) && type %in% c("surface3d","wireframe","tetrahedron_points","isosurface","slice3d","slice_ternary"))) {
    tp <- type %||% if(object$geometry=="volume") "tetrahedron_points" else if(object$geometry=="isosurface") "isosurface" else "surface3d"
    mesh <- if(inherits(object,"mix_spatial_mesh")) object else mix_spatial_mesh(object,
      quantity=extra$quantity %||% if(inherits(object,"mix_multiopt")) "desirability" else "response",
      resolution=resolution,subdivisions=extra$subdivisions %||% 1L,fixed=extra$fixed,
      process_values=extra$process_values,offset_value=extra$offset_value)
    if(tp=="isosurface" && mesh$geometry=="volume") mesh <- mix_isosurface(mesh,extra$iso_level)
    if(tp=="tetrahedron_points") return(.mix_tetra_points(mesh,engine,language,extra$azimuth %||% 45,extra$elevation %||% 25))
    if(tp=="slice_ternary") {
      if(engine!="ggplot2") .mix_stop("slice_ternary uses ggplot2.")
      p <- .mix_slice_gg(mesh,language,extra$bins %||% 10L); if(opened) print(p); return(p)
    }
    if(tp %in% c("slice3d","surface3d","wireframe") && mesh$geometry!="surface") .mix_stop("Response-height plots require a triangular mesh or slice.")
    if(tp=="isosurface" && mesh$geometry!="isosurface") .mix_stop("A tetrahedral isosurface is required.")
    return(.mix_spatial_render(mesh,engine,views,extra$azimuth %||% c(45,225),extra$elevation %||% 25,
       tp=="wireframe" || isTRUE(extra$wireframe),language,extra$main))
  }
  if(inherits(object,"mix_conformity")) {
    if(engine!="ggplot2" || object$spec$q!=3L) .mix_stop("Conformity maps require ggplot2 and exactly three components.")
    type <- match.arg(type %||% if(object$diagnostics$type=="future") "future_probability" else "mean_probability",
                      c("mean_probability","future_probability","mean_se","future_sd","near_optimum_frequency","pareto_frequency","optimum_frequency"))
    d <- object$map; extra <- list(...); resp <- extra$response
    if(type %in% c("mean_se","future_sd") && is.null(resp)) .mix_stop("Supply response for uncertainty maps.")
    if(!is.null(resp)) {
      if(length(resp)!=1L || !resp%in%object$marginal$response || !type%in%c("mean_probability","future_probability","mean_se","future_sd")) .mix_stop("Invalid marginal response or map type.")
      a <- object$marginal[object$marginal$response==resp,,drop=FALSE]
      d$.value <- a[[type]][match(d$candidate_id,a$candidate_id)]
    } else d$.value <- d[[type]]
    if(!any(is.finite(d$.value))) .mix_stop("Requested conformity quantity unavailable.")
    d <- cbind(d,.mix_barycentric_xy(d[object$spec$components]))
    p <- .mix_ternary_frame(ggplot2::ggplot(),object$spec,language)+
      ggplot2::geom_point(data=d,ggplot2::aes(.data$.x,.data$.y,colour=.data$.value),size=2)+
      ggplot2::scale_colour_viridis_c(limits=if(type%in%c("mean_se","future_sd")) NULL else c(0,1))+
      ggplot2::labs(colour=gsub("_"," ",type),title=if(is.null(resp)) if(language=="pt") "Mapa em suporte finito" else "Finite-support map" else resp,
        subtitle=paste(object$diagnostics$evaluated,if(language=="pt") "reajustes avaliados; sem interpola\u00e7\u00e3o" else "evaluated refits; no interpolation"))
    if(opened) print(p); return(p)
  }
  if(inherits(object,"mix_trace_bootstrap")) {
    if(engine!="ggplot2") .mix_stop("Trace bootstrap intervals use ggplot2.")
    if(!is.null(type) && !type%in%c("bootstrap_trace","component_trace")) .mix_stop("Unknown trace bootstrap plot type.")
    extra<-list(...)
    estimand<-match.arg(extra$estimand %||% "effect",c("effect","mean"))
    band<-match.arg(extra$band %||% "simultaneous",c("simultaneous","pointwise"))
    d<-object$table[object$table$.trace_estimand==estimand,,drop=FALSE]
    if(!is.null(extra$component)) {
      if(!all(extra$component%in%object$components)) .mix_stop("Unknown trace component.")
      d<-d[d$.trace_component%in%extra$component,,drop=FALSE]
    }
    if(band=="simultaneous" && object$band_status[[estimand]]!="ok") .mix_stop("Simultaneous band unavailable: ",object$band_status[[estimand]])
    d$.plot_lower<-if(band=="simultaneous") d$.trace_sim_lower else d$.trace_lower
    d$.plot_upper<-if(band=="simultaneous") d$.trace_sim_upper else d$.trace_upper
    if(!any(is.finite(d$.plot_lower)&is.finite(d$.plot_upper))) .mix_stop("No available confidence limits for this plot.")
    p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$.delta,y=.data$.trace_estimate))+
      ggplot2::geom_ribbon(ggplot2::aes(ymin=.data$.plot_lower,ymax=.data$.plot_upper),fill="#0072B2",alpha=.18,na.rm=TRUE)+
      ggplot2::geom_line(colour="#0072B2")+ggplot2::geom_vline(xintercept=0,linetype=3)+
      ggplot2::facet_wrap(~.trace_component)+
      ggplot2::labs(x="Change in original component proportion",y=if(estimand=="effect") "Difference from reference" else "Mean response",
        subtitle=paste0(round(100*object$level,2),"% ",band," ",if(band=="pointwise") object$interval else "finite-grid", " band; ",object$type,"; ",object$successful,"/",object$B," refits"))+
      ggplot2::theme_minimal()
    if(estimand=="effect") p<-p+ggplot2::geom_hline(yintercept=0,linetype=2)
    if(opened) print(p); return(p)
  }
  if(inherits(object,"mix_bootstrap")) {
    if(engine!="ggplot2") .mix_stop("Bootstrap intervals use ggplot2.")
    type<-type%||%"bootstrap_coefficients"
    d<-object$intervals
    if(type=="bootstrap_coefficients") {
      d<-d[d$estimand=="coefficient",,drop=FALSE]
      p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$estimate,y=.data$term))+
        ggplot2::geom_vline(xintercept=0,linetype=2)+ggplot2::geom_segment(ggplot2::aes(x=.data$lower,xend=.data$upper,yend=.data$term),na.rm=TRUE)+ggplot2::geom_point()+ggplot2::labs(x="Estimate and pointwise interval",y=NULL)
    } else if(type=="bootstrap_trace") {
      extra<-list(...); component<-extra$component
      if(is.null(component)||!component%in%names(object$newdata)) .mix_stop("Supply component for the trace x-axis.")
      d<-d[d$estimand=="mean_prediction",,drop=FALSE]
      if(!nrow(d)) .mix_stop("Bootstrap object has no mean predictions.")
      d$x<-object$newdata[[component]][as.integer(d$term)];d<-d[order(d$x),,drop=FALSE]
      if(anyDuplicated(d$x)) .mix_stop("Trace plot requires a single path with distinct x coordinates.")
      p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$x,y=.data$estimate))+ggplot2::geom_ribbon(ggplot2::aes(ymin=.data$lower,ymax=.data$upper),alpha=.2,na.rm=TRUE)+ggplot2::geom_line()+ggplot2::labs(x=component,y="Mean prediction")
    } else .mix_stop("Unknown bootstrap plot type.")
    p<-p+ggplot2::theme_minimal()+ggplot2::labs(subtitle=paste(object$method,object$interval,object$successful,"/",object$B,"successful"))
    if(opened) print(p); return(p)
  }
  if(inherits(object,"mix_design")){type<-type%||%"design";if(engine=="ggplot2"){p<-.mix_design_gg(object$data,object$spec,language,extra$show_region %||% TRUE);if(opened)print(p);return(p)};if(engine=="plotly"){if(!requireNamespace("plotly",quietly=TRUE)).mix_stop("Package 'plotly' is required.");if(object$spec$q==3L){dd<-object$data;cc<-object$spec$components;return(plotly::plot_ly(type="scatterternary",mode="markers",a=dd[[cc[1]]],b=dd[[cc[2]]],c=dd[[cc[3]]],text=paste0(cc[1],"=",signif(dd[[cc[1]]],5),"<br>",cc[2],"=",signif(dd[[cc[2]]],5),"<br>",cc[3],"=",signif(dd[[cc[3]]],5)),hoverinfo="text"))};.mix_stop("Interactive design plotting for q>3 is not yet available.")}}
  if(inherits(object,"mix_fit")){
    type<-type%||%if(object$spec$q==3L)"ternary_contour" else "residuals"
    if(type=="ternary_points") {
      if(engine!="ggplot2") .mix_stop("Ternary points use ggplot2.")
      p <- .mix_ternary_points(object,resolution,extra$process_values,extra$offset_value,language); if(opened) print(p); return(p)
    }
    if(type%in%c("ternary_contour","ternary_filled","heatmap","prediction_variance","mean_se")){
      if(engine!="ggplot2") .mix_stop("Ternary contours use ggplot2; use surface3d for interactive surfaces.")
      p<-.mix_ternary_gg(object,type,resolution,level=extra$level %||% .95,process_values=extra$process_values,offset_value=extra$offset_value,language=language,bins=extra$bins %||% 10L,show_design=extra$show_design %||% FALSE);if(opened)print(p);return(p)
    }
    dg<-mix_diagnose(object);df<-dg$observations
    if(engine!="ggplot2").mix_stop("Diagnostic plots use ggplot2 in this version.")
    if(!requireNamespace("ggplot2",quietly=TRUE)).mix_stop("Package 'ggplot2' is required.")
    if(type=="residuals")p<-ggplot2::ggplot(df,ggplot2::aes(.data$fitted,.data$residual))+ggplot2::geom_point()+ggplot2::geom_hline(yintercept=0)+ggplot2::labs(x="Fitted",y="Residual")+ggplot2::theme_minimal()
    else if(type=="qq")p<-ggplot2::ggplot(df,ggplot2::aes(sample=.data$residual))+ggplot2::stat_qq()+ggplot2::stat_qq_line()+ggplot2::theme_minimal()
    else if(type=="leverage")p<-ggplot2::ggplot(df,ggplot2::aes(.data$leverage,.data$residual,size=.data$cooks_distance))+ggplot2::geom_point()+ggplot2::theme_minimal()
    else .mix_stop("Unsupported mix_fit plot type: ",type)
    if(opened)print(p);return(p)
  }
  if(inherits(object,"mix_design_evaluation")){
    type<-type%||%"fds";if(!requireNamespace("ggplot2",quietly=TRUE)).mix_stop("Package 'ggplot2' is required.")
    if(type=="fds")p<-ggplot2::ggplot(object$fds,ggplot2::aes(.data$fraction,.data$prediction_variance))+ggplot2::geom_line()+ggplot2::labs(x="Fraction of design space",y="Prediction variance")+ggplot2::theme_minimal()
    else if(type=="vdg"){d<-object$vdg;d$bin<-seq_len(nrow(d));p<-ggplot2::ggplot(d,ggplot2::aes(.data$bin,.data$mean))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::geom_line(ggplot2::aes(y=.data$q90),linetype=2)+ggplot2::labs(x="Radial bin",y="Prediction variance")+ggplot2::theme_minimal()}else .mix_stop("Unsupported design-evaluation plot type.")
    if(opened)print(p);return(p)
  }
  if(inherits(object,"mix_effect")){if(!requireNamespace("ggplot2",quietly=TRUE)).mix_stop("Package 'ggplot2' is required.");d<-object$path;focal<-if(!is.null(object$component))object$component else names(object$direction)[which.max(abs(object$direction))];p<-ggplot2::ggplot(d,ggplot2::aes(x=.data[[focal]],y=.data$.prediction))+ggplot2::geom_line()+ggplot2::geom_ribbon(ggplot2::aes(ymin=.data$.lower,ymax=.data$.upper),alpha=.15)+ggplot2::labs(x=focal,y="Predicted response")+ggplot2::theme_minimal();if(opened)print(p);return(p)}
  if(inherits(object,"mix_optimum_ci")){if(!requireNamespace("ggplot2",quietly=TRUE)).mix_stop("Package 'ggplot2' is required.");if(object$optimum$spec$q!=3L).mix_stop("Joint optimum cloud plot currently requires three components.");xy<-.mix_barycentric_xy(object$cloud);d<-cbind(object$cloud,xy);p<-ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.y))+ggplot2::geom_point(alpha=.25)+ggplot2::coord_equal()+ggplot2::theme_void()+ggplot2::labs(title="Bootstrap/parametric cloud of optimum locations");if(opened)print(p);return(p)}
  if(inherits(object,"mix_optimum")){if(!requireNamespace("ggplot2",quietly=TRUE)).mix_stop("Package 'ggplot2' is required.");if(object$spec$q!=3L).mix_stop("Optimum map currently requires three components.");d<-object$near_optimal;xy<-.mix_barycentric_xy(d[object$spec$components]);d<-cbind(d,xy);opxy<-.mix_barycentric_xy(as.data.frame(t(object$composition)));p<-ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.y))+ggplot2::geom_point(ggplot2::aes(fill=.data$.prediction),shape=21)+ggplot2::geom_point(data=cbind(opxy),ggplot2::aes(.data$.x,.data$.y),inherit.aes=FALSE,size=4,shape=4)+ggplot2::coord_equal()+ggplot2::theme_void();if(opened)print(p);return(p)}
  if(inherits(object,"mix_multiopt")){if(!requireNamespace("ggplot2",quietly=TRUE)).mix_stop("Package 'ggplot2' is required.");type<-type%||%"pareto";if(type=="pareto"){r<-names(object$fits);if(length(r)<2L).mix_stop("Pareto plot needs at least two responses.");p<-ggplot2::ggplot(object$candidate_results,ggplot2::aes(x=.data[[r[1]]],y=.data[[r[2]]]))+ggplot2::geom_point(alpha=.15)+ggplot2::geom_point(data=object$pareto,ggplot2::aes(x=.data[[r[1]]],y=.data[[r[2]]]),inherit.aes=FALSE)+ggplot2::theme_minimal()}else if(type %in% c("desirability","overlay")){if(object$spec$q!=3L).mix_stop("Ternary desirability/overlay map needs three components.");d<-object$candidate_results;xy<-.mix_barycentric_xy(d[object$spec$components]);d<-cbind(d,xy);if(type=="overlay"){d$.overlay_status<-factor(ifelse(!d$feasible,"Outside hard bounds",ifelse(d$overall_desirability>0,"Feasible and desirable","Feasible; zero desirability")),levels=c("Outside hard bounds","Feasible; zero desirability","Feasible and desirable"));p<-ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.y,colour=.data$.overlay_status))+ggplot2::geom_point()+ggplot2::labs(colour=if(language=="pt") "Situa\u00e7\u00e3o do candidato" else "Candidate status")+ggplot2::scale_colour_manual(values=c("#999999","#E69F00","#0072B2"),labels=if(language=="pt") c("Fora dos limites","Vi\u00e1vel; desejabilidade zero","Vi\u00e1vel e desej\u00e1vel") else c("Outside hard bounds","Feasible; zero desirability","Feasible and desirable"),drop=FALSE)}else{d$overall_desirability[!d$feasible]<-NA_real_;p<-ggplot2::ggplot(d,ggplot2::aes(.data$.x,.data$.y,fill=.data$overall_desirability))+ggplot2::geom_point(shape=21,na.rm=TRUE)+ggplot2::scale_fill_viridis_c(limits=c(0,1),name=if(language=="pt") "Desejabilidade" else "Desirability")};p<-.mix_ternary_frame(p,object$spec,language)+ggplot2::labs(caption=if(language=="pt") "Candidatos avaliados; sem interpola\u00e7\u00e3o." else "Evaluated candidates; no interpolation.")}else .mix_stop("Unsupported multiresponse plot type.");if(opened)print(p);return(p)}
  .mix_stop("Unsupported object class for mix_plot().")
}

#' @export
plot.mix_fit <- function(x,...) mix_plot(x,...)
#' @export
plot.mix_design <- function(x,...) mix_plot(x,...)
