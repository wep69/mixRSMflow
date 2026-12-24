# Shared linear contrast summaries. Structural zero is not evidence from data.
.mix_effect_summary <- function(object,C,level,adjust) {
  if(length(level)!=1L || !is.finite(level) || level<=0 || level>=1) .mix_stop("Invalid confidence level.")
  if(!inherits(object,"mix_fit") || object$engine!="lm" || object$df_residual<=0 || !is.finite(object$dispersion) || object$dispersion<=0) .mix_stop("Requires an independent Gaussian identity fit with positive residual variance.")
  est <- drop(C%*%object$coefficients)
  se <- sqrt(pmax(0,rowSums((C%*%object$vcov)*C)))
  zero <- rowSums(abs(C))==0
  p <- rep(NA_real_,length(est)); active <- !zero & is.finite(se) & se>0
  p[active] <- 2*stats::pt(abs(est[active]/se[active]),object$df_residual,lower.tail=FALSE)
  crit <- stats::qt((1+level)/2,object$df_residual)
  # Bonferroni confidence intervals are simultaneous over the declared family.
  crit_b <- stats::qt(1-(1-level)/(2*max(1,sum(!zero))),object$df_residual)
  data.frame(estimate=est,se=se,lower=est-crit*se,upper=est+crit*se,
    family_lower=est-crit_b*se,family_upper=est+crit_b*se,p_value=p,
    p_adjusted=stats::p.adjust(p,method=adjust),status=ifelse(zero,"structural_zero",ifelse(active,"ok","unavailable")))
}

#' Additive-departure contrasts for binary and ternary blends
#'
#' @param object Independent Gaussian identity mixture fit.
#' @param anchors Numeric matrix or data frame with named component columns; rows are feasible reference blends with unique row names. Defaults to pure components, which must be feasible.
#' @param max_order Maximum subset size (2 or 3).
#' @param process_values Fixed named numeric process settings; defaults to observed medians.
#' @param goal Whether larger or smaller responses are desirable.
#' @param level Confidence level.
#' @param adjust P-value adjustment (default Holm).
#' @param B Number of bootstrap refits; zero disables bootstrap, otherwise at least 100.
#' @param method Bootstrap resampling method.
#' @param seed Bootstrap seed.
#' @param workers Number of bootstrap workers.
#' @param min_success Minimum success fraction for bootstrap intervals.
#' @return List with contrast table, contrast matrix, anchors and optional shared bootstrap results.
#' @details Equal-weight departures compare the predicted response at the barycenter with the mean of the anchor predictions. A ternary additional departure subtracts 4/9 of the sum of the three binary midpoint departures; it isolates the cubic interaction at the centroid for a full Scheffe cubic on pure anchors, but is a general contrast otherwise. Constant known offsets cancel. Labels use Bonferroni simultaneous intervals, not the sign alone. Inference is conditional on a fixed model and anchors.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' mix_blending_effects(f)$table
#' @export
mix_blending_effects <- function(object,anchors=NULL,max_order=3L,process_values=NULL,
    goal=c("maximize","minimize"),level=.95,adjust="holm",B=0L,
    method=c("parametric","residual","pairs"),seed=1L,workers=1L,min_success=.9) {
  goal<-match.arg(goal); method<-match.arg(method); adjust<-match.arg(adjust,stats::p.adjust.methods)
  if(!inherits(object,"mix_fit") || object$engine!="lm") .mix_stop("Requires a Gaussian identity mix_fit.")
  if(length(max_order)!=1L || !max_order %in% c(2L,3L)) .mix_stop("max_order must be 2 or 3.")
  B <- .mix_count(B,"B",minimum=0L)
  if(B>0L && B<100L) .mix_stop("Use B=0 or B at least 100.")
  if(length(min_success)!=1L || !is.finite(min_success) || min_success<=0 || min_success>1) .mix_stop("Invalid min_success.")
  sp<-object$spec; comps<-sp$components
  if(is.null(anchors)) {anchors<-diag(sp$total,sp$q); dimnames(anchors)<-list(comps,comps)}
  anchors<-as.matrix(anchors)
  if(!is.numeric(anchors) || nrow(anchors)<2L || nrow(anchors)>30L || any(!is.finite(anchors)) || is.null(colnames(anchors)) || anyDuplicated(colnames(anchors)) || !setequal(colnames(anchors),comps)) .mix_stop("Supply 2 to 30 numeric anchors with named component columns.")
  anchors<-anchors[,comps,drop=FALSE]; if(is.null(rownames(anchors))) rownames(anchors)<-paste0("blend",seq_len(nrow(anchors)))
  if(anyNA(rownames(anchors)) || any(!nzchar(rownames(anchors))) || anyDuplicated(rownames(anchors)) || anyDuplicated(as.data.frame(anchors))) .mix_stop("Anchors and their names must be distinct.")
  if(!all(apply(anchors,1L,.mix_feasible,spec=sp))) .mix_stop("All anchors must be feasible; supply feasible blends for a restricted region.")
  if(is.null(process_values)) process_values<-vapply(object$process,function(nm) stats::median(object$data[[nm]]),numeric(1))
  if(length(object$process) && (!is.numeric(process_values) || anyDuplicated(names(process_values)) || !setequal(names(process_values),object$process) || any(!is.finite(process_values)))) .mix_stop("Invalid process settings.")
  basis<-function(x) {
    d<-as.data.frame(x,check.names=FALSE); names(d)<-comps
    if(!all(apply(as.matrix(d),1L,.mix_feasible,spec=sp))) .mix_stop("Infeasible barycenter.")
    for(nm in object$process) d[[nm]]<-process_values[[nm]]
    .mix_new_basis(object,d)
  }
  X<-basis(anchors)
  departure<-function(ids) drop(basis(matrix(colMeans(anchors[ids,,drop=FALSE]),nrow=1L))-colMeans(X[ids,,drop=FALSE]))
  rows<-list(); meta<-list(); k<-0L
  add<-function(ids,kind,crow) {
    k<<-k+1L; rows[[k]]<<-crow
    meta[[k]]<<-data.frame(anchors=paste(rownames(anchors)[ids],collapse=" + "),order=length(ids),contrast=kind)
  }
  for(m in seq.int(2L,min(max_order,nrow(anchors)))) {
    sets<-utils::combn(nrow(anchors),m)
    for(j in seq_len(ncol(sets))) {
      ids<-sets[,j]; c0<-departure(ids); add(ids,"total_departure",c0)
      if(m==3L) {pairs<-utils::combn(ids,2L); cp<-Reduce(`+`,lapply(seq_len(ncol(pairs)),function(h) departure(pairs[,h])))
        add(ids,"additional_ternary",c0-(4/9)*cp)}
    }
  }
  C<-do.call(rbind,rows); colnames(C)<-colnames(object$X)
  # Remove round-off only relative to the scale of the fitted basis.
  scale<-pmax(1,apply(abs(X),2L,max)); C[abs(sweep(C,2L,scale,"/"))<64*.Machine$double.eps]<-0
  tab<-cbind(do.call(rbind,meta),.mix_effect_summary(object,C,level,adjust)); rownames(tab)<-NULL
  sign_goal<-if(goal=="maximize") 1 else -1
  tab$interpretation<-ifelse(tab$status=="structural_zero","structural_additivity",ifelse(tab$status!="ok","unavailable",ifelse(sign_goal*tab$estimate>0 & tab$family_lower*tab$family_upper>0,"synergistic",ifelse(sign_goal*tab$estimate<0 & tab$family_lower*tab$family_upper>0,"antagonistic","inconclusive"))))
  boot<-NULL; critical<-NA_real_; band_status<-"not_requested"
  if(B>0L) {
    if(as.double(B)*nrow(C)>1e7) .mix_stop("Bootstrap contrast grid too large.")
    boot<-mix_bootstrap(object,B=B,method=method,seed=seed,workers=workers,level=level)
    u<-.mix_trace_intervals(boot$draws%*%t(C),tab$estimate,tab$status=="structural_zero",level,"percentile",NULL,boot$successful/B>=min_success)
    tab$boot_lower<-u$ci[,1]; tab$boot_upper<-u$ci[,2]; tab$boot_sim_lower<-u$band[,1]; tab$boot_sim_upper<-u$band[,2]; tab$boot_status<-u$status
    critical<-u$critical; band_status<-u$band_status
  }
  list(table=tab,contrast=C,anchors=anchors,goal=goal,process_values=process_values,level=level,adjust=adjust,bootstrap=boot,critical=critical,band_status=band_status)
}

#' Directional component importance on feasible paths
#' @param object Independent Gaussian identity mixture fit.
#' @param type Cox or Piepel directions.
#' @param reference Feasible reference composition.
#' @param n Number of grid points per path.
#' @param process_values Fixed named process settings.
#' @param offset_value Known constant offset, required for offset models.
#' @param level Confidence level.
#' @param adjust P-value adjustment method.
#' @param delta Finite-difference step.
#' @param equivalence_margin Optional positive common threshold for absolute local slopes; TOST with adjusted p-values.
#' @return List with importance table, slope contrasts, joint test and traces.
#' @details RMS is the square root of the trapezoidal mean squared departure along a feasible path. Normalized scores are descriptive relative path sensitivity, not variance shares or causal effects. The joint F test uses independent contrast rows only. Local equivalence does not justify removing a component globally.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' mix_component_importance(f, n = 21)$table
#' @export
mix_component_importance <- function(object,type=c("cox","piepel"),reference=NULL,n=101L,
    process_values=NULL,offset_value=NULL,level=.95,adjust="holm",delta=1e-5,equivalence_margin=NULL) {
  type<-match.arg(type); adjust<-match.arg(adjust,stats::p.adjust.methods)
  if(!inherits(object,"mix_fit") || object$engine!="lm" || object$df_residual<=0 || !is.finite(object$dispersion) || object$dispersion<=0) .mix_stop("Requires an independent Gaussian identity fit with positive residual variance.")
  if(length(level)!=1L || !is.finite(level) || level<=0 || level>=1) .mix_stop("Invalid confidence level.")
  if(!is.null(equivalence_margin) && (length(equivalence_margin)!=1L || !is.finite(equivalence_margin) || equivalence_margin<=0)) .mix_stop("Invalid equivalence margin.")
  n<-.mix_count(n,"n",minimum=2L); comps<-object$spec$components
  if(!is.null(object$offset) && is.null(offset_value)) .mix_stop("Supply offset_value for offset models.")
  if(!is.null(names(reference))) {if(anyDuplicated(names(reference)) || !setequal(names(reference),comps)) .mix_stop("Invalid reference names."); reference<-reference[comps]}
  if(!.mix_feasible(reference %||% object$spec$center,object$spec)) .mix_stop("reference must be feasible.")
  if(length(delta)!=1L || !is.finite(delta) || delta<=0) .mix_stop("Invalid delta.")
  traces<-stats::setNames(lapply(comps,function(cmp) tryCatch(mix_effects(object,type=type,component=cmp,reference=reference,n=n,process_values=process_values,offset_value=offset_value,level=level,delta=delta),error=function(e)e)),comps)
  C<-matrix(NA_real_,length(comps),ncol(object$X),dimnames=list(comps,colnames(object$X)))
  tab<-data.frame(component=comps,span=NA_real_,rms=NA_real_,response_range=NA_real_,endpoint_effect=NA_real_,path_status=rep("ok",length(comps)))
  for(i in seq_along(traces)) {
    e<-traces[[i]]; if(inherits(e,"error")) {tab$path_status[i]<-conditionMessage(e); next}
    t<-e$path$.delta; y<-e$path$.effect_link; span<-diff(range(t)); tab$span[i]<-span
    if(span<=object$spec$tol || any(!is.finite(e$slope_contrast))) {tab$path_status[i]<-"no_feasible_direction"; next}
    C[i,]<-e$slope_contrast; tab$rms[i]<-sqrt(sum(diff(t)*(utils::head(y,-1L)^2+utils::tail(y,-1L)^2)/2)/span)
    tab$response_range[i]<-diff(range(y)); tab$endpoint_effect[i]<-e$total_effect_link["estimate"]
  }
  good<-which(rowSums(!is.finite(C))==0L); joint<-NULL
  stats0<-.mix_effect_summary(object,matrix(0,1L,ncol(C)),level,adjust)[rep(NA_integer_,nrow(C)),,drop=FALSE]
  if(length(good)) {
    stats0[good,]<-.mix_effect_summary(object,C[good,,drop=FALSE],level,adjust)
    q<-qr(t(C[good,,drop=FALSE])); if(q$rank>0L) joint<-mix_linear_hypothesis(object,C[good[q$pivot[seq_len(q$rank)]],,drop=FALSE])$test
  }
  names(stats0)[1]<-"slope"; tab<-cbind(tab,stats0); rownames(tab)<-NULL
  den<-sum(tab$rms,na.rm=TRUE); tab$relative_importance<-if(den>0) tab$rms/den else NA_real_
  tab$rank<-rank(-tab$rms,na.last="keep",ties.method="min")
  if(!is.null(equivalence_margin)) {
    pe<-rep(NA_real_,nrow(tab)); ok<-which(is.finite(tab$se) & tab$se>0)
    pe[ok]<-pmax(stats::pt((tab$slope[ok]+equivalence_margin)/tab$se[ok],object$df_residual,lower.tail=FALSE),stats::pt((tab$slope[ok]-equivalence_margin)/tab$se[ok],object$df_residual))
    tab$p_equivalence<-pe; tab$p_equivalence_adjusted<-stats::p.adjust(pe,method=adjust)
    tab$local_equivalent<-tab$p_equivalence_adjusted<1-level
  }
  list(table=tab,slope_contrast=C,joint_test=joint,traces=traces,level=level,adjust=adjust,equivalence_margin=equivalence_margin)
}

#' Test exact aggregation restrictions for two components
#' @param object Full independent Gaussian Scheffe linear or quadratic fit without process variables.
#' @param components Two distinct component names.
#' @return Joint F test and restricted coefficients/covariance, as in mix_linear_hypothesis.
#' @details Tests equality of linear coefficients, zero mutual quadratic coefficient, and equality of quadratic interactions with all remaining components. These imply dependence on their sum only, throughout the simplex. Failure to reject is not evidence of practical equivalence. No automatic refit or component removal is performed.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' mix_component_merge_test(f, c("A", "B"))$test
#' @export
mix_component_merge_test <- function(object,components) {
  if(!inherits(object,"mix_fit") || !object$model %in% c("scheffe_linear","scheffe_quadratic") || length(object$process)) .mix_stop("Requires a full Scheffe linear or quadratic fit without process variables.")
  sp<-object$spec; nm<-sp$components
  if(length(components)!=2L || anyNA(components) || anyDuplicated(components) || !all(components %in% nm)) .mix_stop("Supply two distinct component names.")
  canonical<-colnames(.mix_scheffe_terms(matrix(0,1L,sp$q,dimnames=list(NULL,nm)),object$model))
  terms<-colnames(object$X); if(!setequal(terms,canonical)) .mix_stop("Requires the full model basis.")
  row<-function(a,b=NULL) {z<-stats::setNames(rep(0,length(terms)),terms); z[a]<-1; if(!is.null(b)) z[b]<--1; z}
  pair<-function(a,b) paste(nm[sort(match(c(a,b),nm))],collapse=":")
  a<-components[1]; b<-components[2]; rows<-list(row(a,b))
  if(object$model=="scheffe_quadratic") {
    rows<-c(rows,list(row(pair(a,b))))
    for(k in setdiff(nm,components)) rows<-c(rows,list(row(pair(a,k),pair(b,k))))
  }
  C<-do.call(rbind,rows); out<-mix_linear_hypothesis(object,C); out$components<-components; out
}
