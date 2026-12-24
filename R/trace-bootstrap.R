# Pointwise intervals and a joint finite-grid band for a family of linear estimands.
.mix_trace_intervals <- function(draws, estimate, fixed, level, interval, jack, usable) {
  k <- length(estimate)
  se <- apply(draws,2L,stats::sd)
  ci <- matrix(NA_real_,k,2L); band <- ci
  status <- rep("ok",k); critical <- NA_real_
  if (usable) {
    a <- (1-level)/2
    ci <- t(vapply(seq_len(k),function(j) {
      if (fixed[j]) return(rep(estimate[j],2L))
      if (interval=="percentile") return(as.numeric(stats::quantile(draws[,j],c(a,1-a),names=FALSE)))
      if (any(!is.finite(jack[,j]))) return(c(NA_real_,NA_real_))
      .mix_boot_bca(draws[,j],estimate[j],jack[,j],level)
    },numeric(2)))
    status[!stats::complete.cases(ci)] <- "BCa undefined or insufficient tail resolution"
    active <- !fixed
    # A zero-variance nonstructural row cannot be standardized; do not silently
    # omit it and advertise simultaneous coverage of the entire family.
    if (!any(active)) {critical <- 0; band <- cbind(estimate,estimate)}
    else if (all(is.finite(se[active]) & se[active]>0)) {
      z <- sweep(sweep(draws[,active,drop=FALSE],2L,estimate[active],"-"),2L,se[active],"/")
      critical <- as.numeric(stats::quantile(apply(abs(z),1L,max),level,type=1,names=FALSE))
      band <- cbind(estimate-critical*se,estimate+critical*se)
      if(any(fixed)) band[fixed,] <- cbind(estimate[fixed],estimate[fixed])
    }
  } else status[] <- "Insufficient successful refits"
  list(se=se,ci=ci,band=band,critical=critical,status=status,
       band_status=if(!usable) "insufficient_refits" else if(!is.finite(critical)) "zero_or_invalid_bootstrap_sd" else "ok")
}

#' Shared-resample confidence bands for component traces
#'
#' Computes Cox or Piepel traces with a common set of Gaussian linear-model
#' refits. Pointwise percentile or pairs-BCa intervals are available for mean
#' responses and differences from a fixed reference. Approximate simultaneous
#' bands use the bootstrap maximum absolute standardized deviation over the
#' supplied finite grid, jointly over all requested components, separately for
#' each estimand family. They are not continuous-domain or prediction bands.
#' Model selection, process settings and reference are held fixed. Dependent
#' observations, mixed models and GLMs are not supported.
#' @param object A fitted independent Gaussian identity `mix_fit` object.
#' @param components Unique component names; default all components.
#' @param type Cox or Piepel directions.
#' @param reference Fixed feasible reference composition.
#' @param n Number of requested grid points per trace; reference is always included.
#' @param process_values Fixed named process settings.
#' @param offset_value Known constant offset, required for offset models.
#' @param B Number of attempted bootstrap refits (at least 100; recommend 2000 or more).
#' @param method Residual, parametric or pairs resampling.
#' @param interval Percentile or BCa pointwise intervals (BCa only for pairs).
#' @param level Confidence level.
#' @param seed Integer seed for reproducible refits.
#' @param workers Number of PSOCK workers; default serial.
#' @param min_success Minimum successful fraction for reporting inference.
#' @return A `mix_trace_bootstrap` object with a long table, shared bootstrap
#'   coefficient draws, trace geometry, failure records and band diagnostics.
#' @examples
#' sp <- mix_spec(c("A","B","C"))
#' d <- mix_demo_data("mixture", n_rep=3, seed=2)
#' f <- mix_fit("response",d,sp)
#' b <- mix_trace_bootstrap(f,n=11,B=100,seed=12)
#' head(b$table)
#' @export
mix_trace_bootstrap <- function(object,components=NULL,type=c("cox","piepel"),
    reference=NULL,n=101L,process_values=NULL,offset_value=NULL,B=1000L,
    method=c("residual","parametric","pairs"),interval=c("percentile","bca"),
    level=.95,seed=1L,workers=1L,min_success=.9) {
  type <- match.arg(type); method <- match.arg(method); interval <- match.arg(interval)
  if(!inherits(object,"mix_fit") || object$engine!="lm") .mix_stop("Trace bootstrap requires an independent Gaussian identity mix_fit.")
  if(interval=="bca" && method!="pairs") .mix_stop("BCa requires pairs resampling.")
  B <- .mix_count(B,"B",minimum=100L)
  n <- .mix_count(n,"n",minimum=2L)
  if(length(min_success)!=1L || !is.numeric(min_success) || !is.finite(min_success) || min_success<=0 || min_success>1) .mix_stop("min_success must be in (0,1].")
  components <- components %||% object$spec$components
  if(!is.character(components) || !length(components) || anyNA(components) || anyDuplicated(components) || !all(components %in% object$spec$components)) .mix_stop("Supply unique valid component names.")
  # Avoid collisions between package trace metadata and user variables.
  reserved <- c(".trace_component",".trace_point",".trace_estimand",".trace_estimate",".trace_se",".trace_lower",".trace_upper",".trace_sim_lower",".trace_sim_upper",".trace_status",".delta",".prediction",".se_link",".lower",".upper",".effect_link",".effect_se",".effect_lower",".effect_upper",".effect_response")
  if(any(c(object$spec$components,object$process) %in% reserved)) .mix_stop("Component/process names collide with reserved trace columns.")
  traces <- stats::setNames(lapply(components,function(cmp) mix_effects(object,type=type,component=cmp,reference=reference,n=n,process_values=process_values,level=level,offset_value=offset_value)),components)
  paths <- lapply(traces,function(e) {
    d <- e$path[,c(object$spec$components,object$process,".delta"),drop=FALSE]
    d$.trace_component <- e$component; d$.trace_point <- seq_len(nrow(d)); d
  })
  if(sum(vapply(paths,nrow,integer(1)))*as.double(B)>1e7) .mix_stop("Trace bootstrap grid is too large; reduce n, B or number of components.")
  path <- do.call(rbind,unname(paths)); rownames(path)<-NULL
  X <- .mix_new_basis(object,path)
  ref_index <- vapply(components,function(cmp) {
    i <- which(path$.trace_component==cmp & path$.delta==0)
    if(length(i)!=1L) .mix_stop("Each trace must contain exactly one reference point.")
    i
  },integer(1))
  C <- X-X[ref_index[match(path$.trace_component,components)],,drop=FALSE]
  # Refit once per replicate; mean and effect use the same coefficients.
  boot <- mix_bootstrap(object,B=B,method=method,interval="percentile",level=level,seed=seed,workers=workers)
  beta <- unname(object$coefficients); offset <- offset_value %||% 0
  usable <- boot$successful/B>=min_success
  if(!usable) .mix_warn("Successful refit fraction below min_success; trace confidence intervals and bands withheld.")
  jack <- NULL
  if(interval=="bca" && usable) {
    N <- nrow(object$X); off <- object$offset %||% rep(0,N)
    jack <- t(vapply(seq_len(N),function(i) {
      f <- stats::lm.wfit(object$X[-i,,drop=FALSE],object$y[-i],object$weights[-i],offset=off[-i])
      if(f$rank<ncol(object$X) || any(!is.finite(f$coefficients))) return(rep(NA_real_,ncol(object$X)))
      unname(f$coefficients)
    },numeric(ncol(object$X))))
  }
  families <- list(mean=X,effect=C)
  tabs <- lapply(names(families),function(kind) {
    F <- families[[kind]]; o <- if(kind=="mean") offset else 0
    est <- drop(F%*%beta)+o
    draws <- boot$draws%*%t(F)+o
    fixed <- rowSums(abs(F))==0
    J <- if(is.null(jack)) NULL else jack%*%t(F)+o
    u <- .mix_trace_intervals(draws,est,fixed,level,interval,J,usable)
    tab <- path; tab$.trace_estimand<-kind; tab$.trace_estimate<-est
    tab$.trace_se<-u$se; tab$.trace_lower<-u$ci[,1]; tab$.trace_upper<-u$ci[,2]
    tab$.trace_sim_lower<-u$band[,1]; tab$.trace_sim_upper<-u$band[,2]; tab$.trace_status<-u$status
    list(table=tab,critical=u$critical,band_status=u$band_status)
  })
  table <- do.call(rbind,lapply(tabs,function(z) z$table)); rownames(table)<-NULL
  structure(list(table=table,traces=traces,bootstrap=boot,components=components,type=type,
    method=method,interval=interval,level=level,min_success=min_success,successful=boot$successful,B=B,
    critical=stats::setNames(vapply(tabs,function(z) z$critical,numeric(1)),names(families)),
    band_status=stats::setNames(vapply(tabs,function(z) z$band_status,character(1)),names(families)),
    band_scope="finite_grid_all_components_separate_estimand_families",
    audit=list(.mix_audit("mix_trace_bootstrap",list(method=method,interval=interval,seed=seed,B=B,successful=boot$successful)))),class="mix_trace_bootstrap")
}
