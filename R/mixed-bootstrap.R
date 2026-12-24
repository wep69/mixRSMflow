# Independent outer clusters are sampled intact; all nested IDs are renewed.
.mix_cluster_sample <- function(dat, groups) {
  units <- split(seq_len(nrow(dat)), dat[[groups[1L]]], drop=TRUE)
  draw <- sample.int(length(units), length(units), replace=TRUE)
  chunks <- lapply(seq_along(draw), function(i) {
    z <- dat[units[[draw[i]]],,drop=FALSE]
    for (g in groups) z[[g]] <- paste0(i, ":", as.character(z[[g]]))
    z
  })
  ans <- do.call(rbind,chunks); rownames(ans) <- NULL
  for (g in groups) ans[[g]] <- factor(ans[[g]])
  list(data=ans, source=names(units)[draw])
}

.mix_mixed_boot_stats <- function(fit, safe, terms) {
  b <- lme4::fixef(fit)
  if (!identical(names(b),safe) || any(!is.finite(b))) .mix_stop("Fixed-effect rank or coefficient labels changed.")
  v <- as.data.frame(lme4::VarCorr(fit))
  keys <- paste(v$grp,ifelse(is.na(v$var1),"",v$var1),ifelse(is.na(v$var2),"",v$var2),sep=":")
  if (anyDuplicated(keys) || any(!is.finite(v$vcov))) .mix_stop("Invalid variance components.")
  list(beta=stats::setNames(as.numeric(b),terms), variance=stats::setNames(v$vcov,keys))
}

.mix_mixed_boot_convergence <- function(fit) {
  conv <- fit@optinfo$conv
  msg <- as.character(conv$lme4$messages)
  msg <- msg[!grepl("boundary \\(singular\\) fit",msg)]
  code <- unlist(conv$opt,use.names=FALSE)
  lcode <- unlist(conv$lme4$code,use.names=FALSE)
  list(ok=(!length(code) || all(code==0)) && (!length(lcode) || all(lcode==0)) && !length(msg),
       message=paste(c(if(any(code!=0)) paste("optimizer",code),if(any(lcode!=0)) paste("lme4",lcode),msg),collapse="; "))
}

# Namespace-level worker: do not serialize the caller's result matrices.
.mix_mixed_boot_refit <- function(seed, fit, dat, groups, method, safe, terms, variance_names) {
  set.seed(seed)
  notes <- character(); source <- NULL; stage <- "simulation"; sing <- NA
  result <- tryCatch(withCallingHandlers({
    if (method == "parametric") {
      yy <- stats::simulate(fit, nsim=1L, re.form=NA)[[1L]]
      stage <- "refit"
      f <- lme4::refit(fit, newresp=yy)
    } else {
      stage <- "resampling"
      sampled <- .mix_cluster_sample(dat, groups); source <- sampled$source
      stage <- "refit"
      f <- lme4::lmer(stats::formula(fit), data=sampled$data, REML=lme4::isREML(fit))
    }
    stage <- "convergence"
    sing <- lme4::isSingular(f); cv <- .mix_mixed_boot_convergence(f)
    if (!cv$ok) list(status="nonconverged", detail=cv$message) else {
      stage <- "extraction"
      if (!identical(names(lme4::fixef(f)), safe)) .mix_stop("Fixed-effect rank or coefficient labels changed.")
      st <- .mix_mixed_boot_stats(f, safe, terms)
      if (!setequal(names(st$variance), variance_names)) .mix_stop("Variance component structure changed.")
      list(status="ok", detail="", st=st)
    }
  }, warning=function(w) {notes <<- c(notes, conditionMessage(w)); invokeRestart("muffleWarning")},
     message=function(m) {notes <<- c(notes, conditionMessage(m)); invokeRestart("muffleMessage")}),
     error=function(e) list(status="refit_failed", detail=conditionMessage(e)))
  result$singular <- sing; result$source <- source
  result$stage <- if (result$status == "ok") "complete" else stage
  result$notes <- notes
  result
}

# Proportions and Monte Carlo SE conditional on the explicitly named denominator.
.mix_mixed_boot_rate <- function(event, denominator, label) {
  n <- sum(denominator); k <- sum(event & denominator)
  rate <- if (n) k/n else NA_real_
  data.frame(metric=label, count=k, denominator=n, rate=rate,
             mcse=if (n) sqrt(rate*(1-rate)/n) else NA_real_)
}

#' Bootstrap a Gaussian mixed mixture model
#'
#' @param object A Gaussian `mix_fit_mixed` object fitted with lmer.
#' @param B Number of attempted replicates (2 to 10000).
#' @param method Unconditional parametric simulation or whole-cluster cases bootstrap.
#' @param groups For cluster resampling, all simple random-intercept grouping columns, ordered outermost to innermost; IDs must be globally nested.
#' @param newdata Optional feasible prediction settings for population means.
#' @param candidates Optional finite feasible candidate data frame for reoptimization; process settings must be supplied as columns.
#' @param goal Maximize, minimize, target or cost.
#' @param target Finite target for target optimization.
#' @param response_bounds Lower and upper bounds on the fitted mean.
#' @param costs Named nonnegative unit costs for all components, required for cost optimization.
#' @param amount Positive total amount for linear ingredient cost.
#' @param level Marginal percentile confidence level.
#' @param seed Nonnegative integer seed; caller RNG state restored.
#' @param min_success Minimum accepted refit fraction for reporting intervals.
#' @param workers Number of PSOCK workers (1 to 100); installed matching package required for parallel execution.
#' @return List of draws, marginal intervals, replicate diagnostics and candidate selection frequencies.
#' @examples
#' if (requireNamespace("lme4", quietly = TRUE)) {
#'   sp <- mix_spec(c("A", "B"))
#'   d <- mix_split_plot_design(sp, list(temp = c(20, 40)), "temp",
#'     blocks = 8, whole_plot_reps = 2, base_type = "simplex_lattice", degree = 1)$data
#'   set.seed(81)
#'   b <- rnorm(max(d$.block)); w <- rnorm(max(d$.whole_plot), sd = .5)
#'   d$y <- with(d, 2*A + 4*B + .05*temp + b[.block] + w[.whole_plot]) +
#'     rnorm(nrow(d), sd = .2)
#'   f <- mix_fit_mixed("y", d, sp, random = "(1|.block)+(1|.whole_plot)",
#'     model = "scheffe_linear", process = "temp", process_order = 1)
#'   # Small B for demonstration only.
#'   bt <- mix_mixed_bootstrap(f, B = 10, method = "parametric", seed = 81)
#'   bt$diagnostics
#' }
#' @export
mix_mixed_bootstrap <- function(object, B=1000L, method=c("parametric","cluster"), groups=NULL,
                                newdata=NULL, candidates=NULL, goal=c("maximize","minimize","target","cost"),
                                target=NULL, response_bounds=c(-Inf,Inf), costs=NULL, amount=1,
                                level=.95, seed=1L, min_success=.8, workers=1L) {
  if (!requireNamespace("lme4",quietly=TRUE)) .mix_stop("Package lme4 is required.")
  if (!inherits(object,"mix_fit_mixed") || !inherits(object$fit,"lmerMod") || !is.null(object$family)) .mix_stop("Only Gaussian lmer mixture models are supported.")
  B <- .mix_count(B,"B",minimum=2L); if (B>10000L) .mix_stop("B exceeds 10000.")
  seed <- .mix_count(seed,"seed",minimum=0L,maximum=.Machine$integer.max)
  workers <- .mix_count(workers,"workers",minimum=1L,maximum=100L)
  method <- match.arg(method); goal <- match.arg(goal)
  if (length(level)!=1L || !is.finite(level) || level<=0 || level>=1 || length(min_success)!=1L || !is.finite(min_success) || min_success<=0 || min_success>1) .mix_stop("Invalid level or min_success.")
  if (!is.numeric(response_bounds) || length(response_bounds)!=2L || anyNA(response_bounds) || response_bounds[1]>response_bounds[2]) .mix_stop("Invalid response_bounds.")
  if (goal=="target" && (length(target)!=1L || !is.numeric(target) || !is.finite(target))) .mix_stop("A finite target is required.")
  if (length(amount)!=1L || !is.numeric(amount) || !is.finite(amount) || amount<=0) .mix_stop("amount must be positive.")
  fit <- object$fit; dat <- object$augmented_data; comp <- object$spec$components
  if (nrow(dat)!=stats::nobs(fit) || anyNA(dat[,object$safe_names,drop=FALSE])) .mix_stop("Original fitted rows must match augmented data.")
  if (!.mix_mixed_boot_convergence(fit)$ok) .mix_stop("Resolve original model convergence before bootstrap.")
  if (lme4::isSingular(fit)) .mix_warn("Original fit is singular; bootstrap is conditional on the boundary estimate.")
  if (method=="cluster") {
    cn <- lme4::getME(fit,"cnms"); fl <- lme4::getME(fit,"flist")
    if (!is.character(groups) || !length(groups) || anyDuplicated(groups) || !setequal(groups,names(fl)) || !all(groups %in% names(dat)) ||
        !all(vapply(cn,function(x) identical(x,"(Intercept)"),logical(1))) || anyDuplicated(names(cn))) .mix_stop("Cluster bootstrap requires all simple random-intercept groups, outermost first.")
    if (any(groups %in% c(comp,object$process,object$safe_names,object$response,".mix_response"))) .mix_stop("Grouping columns cannot be mixture, response or process columns.")
    if (anyNA(dat[,groups,drop=FALSE])) .mix_stop("Grouping columns cannot be missing.")
    for (g in groups) if (!identical(match(dat[[g]],unique(dat[[g]])),match(as.character(fl[[g]]),unique(as.character(fl[[g]]))))) .mix_stop("Grouping columns do not match fitted partitions.")
    if (length(unique(dat[[groups[1L]]]))<2L) .mix_stop("At least two outer clusters required.")
    if (length(unique(dat[[groups[1L]]]))<10L) .mix_warn("Few independent outer clusters; cases-bootstrap intervals may be unreliable.")
    if (length(groups)>1L) for (i in 2:length(groups)) {
      nparent <- vapply(split(dat[[groups[i-1L]]],dat[[groups[i]]],drop=TRUE),function(z) length(unique(z)),integer(1))
      if (any(nparent!=1L)) .mix_stop("Crossed or non-globally-unique nested IDs are unsupported for cluster resampling.")
    }
  } else if (!is.null(groups)) .mix_stop("groups is only used for cluster resampling.")
  basis <- function(nd) {
    nd <- as.data.frame(nd)
    if (!nrow(nd) || !all(c(comp,object$process) %in% names(nd)) || any(!vapply(nd[,c(comp,object$process),drop=FALSE],is.numeric,logical(1)))) .mix_stop("Prediction data must include finite numeric mixture and process columns.")
    if (any(!is.finite(as.matrix(nd[,c(comp,object$process),drop=FALSE]))) || any(!vapply(seq_len(nrow(nd)),function(i) .mix_feasible(unlist(nd[i,comp,drop=FALSE]),object$spec),logical(1)))) .mix_stop("Prediction rows violate the mixture specification.")
    for (nm in object$process) if (any(nd[[nm]]<min(object$data[[nm]]) | nd[[nm]]>max(object$data[[nm]]))) .mix_stop("Process setting outside observed range.")
    X <- do.call(mix_basis,c(list(data=nd,spec=object$spec,model=object$model,process=object$process,mixture_process=object$mixture_process),object$basis_args))
    if (!all(object$basis_names %in% colnames(X))) .mix_stop("Prediction basis missing fitted terms.")
    X <- X[,object$basis_names,drop=FALSE]
    if (any(!is.finite(X))) .mix_stop("Nonfinite prediction basis.")
    X
  }
  nd <- if (is.null(newdata)) NULL else as.data.frame(newdata)
  cand <- if (is.null(candidates)) NULL else as.data.frame(candidates)
  Xp <- if (is.null(nd)) NULL else basis(nd)
  Xc <- if (is.null(cand)) NULL else basis(cand)
  k <- if (is.null(Xc)) 0L else nrow(Xc)
  if (goal=="cost" && (is.null(costs) || !k)) .mix_stop("Cost optimization requires costs and candidates.")
  cost <- rep(NA_real_,k)
  if (!is.null(costs)) {
    if (!is.numeric(costs) || anyDuplicated(names(costs)) || !setequal(names(costs),comp) || any(!is.finite(costs) | costs<0)) .mix_stop("Invalid named costs.")
    if (k) cost <- drop(as.matrix(cand[,comp,drop=FALSE]) %*% costs[comp])*amount/object$spec$total
  }
  if (as.double(B)*(k+(if(is.null(Xp)) 0 else nrow(Xp)))>2e7) .mix_stop("Requested bootstrap prediction support exceeds memory guard.")
  evaluate <- function(beta) {
    pred <- if (is.null(Xp)) numeric() else drop(Xp %*% beta)
    j <- NA_integer_; opt <- rep(NA_real_,length(comp)+2L); invalid <- any(!is.finite(pred))
    if (k) {
      y <- drop(Xc %*% beta)
      invalid <- invalid || any(!is.finite(y))
      score <- switch(goal,maximize=y,minimize=-y,target=-abs(y-target),cost=-cost)
      ids <- which(is.finite(y)&is.finite(score)&y>=response_bounds[1]&y<=response_bounds[2])
      if (length(ids)) {j <- ids[which.max(score[ids])]; opt <- c(as.numeric(unlist(cand[j,comp,drop=FALSE])),y[j],cost[j])}
    }
    list(pred=pred,j=j,opt=opt,invalid=invalid)
  }
  base <- .mix_mixed_boot_stats(fit,object$safe_names,object$basis_names); e0 <- evaluate(base$beta)
  if (e0$invalid) .mix_stop("Nonfinite reference population prediction.")
  if (as.double(B)*(length(base$beta)+length(base$variance))>2e7) .mix_stop("Requested coefficient and variance draws exceed memory guard.")
  co <- matrix(NA_real_,B,length(base$beta),dimnames=list(NULL,names(base$beta)))
  va <- matrix(NA_real_,B,length(base$variance),dimnames=list(NULL,names(base$variance)))
  pr <- matrix(NA_real_,B,length(e0$pred),dimnames=list(NULL,if(length(e0$pred)) paste0("row",seq_along(e0$pred)) else NULL))
  op <- matrix(NA_real_,B,length(e0$opt),dimnames=list(NULL,c(comp,".prediction",".cost")))
  status <- rep("refit_failed",B); singular <- rep(NA,B); details <- rep("",B); selected <- rep(NA_integer_,B); source <- vector("list",B)
  had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had) old <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  set.seed(seed); seeds <- sample.int(.Machine$integer.max,B,replace=FALSE)
  stages <- rep("",B); replicate_notes <- vector("list",B)
  args <- list(fit=fit,dat=if(method=="cluster") dat else NULL,groups=groups,method=method,
               safe=object$safe_names,terms=object$basis_names,variance_names=names(base$variance))
  # PSOCK is portable to Windows. The seed belongs to the replicate, not worker.
  if (workers>1L) {
    cl <- parallel::makePSOCKcluster(min(workers,B)); on.exit(parallel::stopCluster(cl),add=TRUE)
    master_version <- as.character(utils::packageVersion("mixRSMflow"))
    ready <- parallel::clusterCall(cl,function(paths,version,rng_kind) {
      .libPaths(paths)
      do.call(RNGkind,as.list(rng_kind))
      if (!requireNamespace("mixRSMflow",quietly=TRUE) || !requireNamespace("lme4",quietly=TRUE)) return(FALSE)
      identical(as.character(utils::packageVersion("mixRSMflow")),version)
    },.libPaths(),master_version,RNGkind())
    if (!all(unlist(ready))) .mix_stop("PSOCK workers require the same installed mixRSMflow version and lme4.")
    reps <- do.call(parallel::parLapply,c(list(cl=cl,X=seeds,fun=.mix_mixed_boot_refit),args))
  } else reps <- do.call(lapply,c(list(X=seeds,FUN=.mix_mixed_boot_refit),args))
  for (i in seq_len(B)) {
    result <- reps[[i]]
    source[i] <- list(result$source); replicate_notes[i] <- list(result$notes)
    status[i] <- result$status; singular[i] <- result$singular; stages[i] <- result$stage
    details[i] <- paste(c(result$detail,result$notes),collapse="; ")
    if (!is.null(result$st)) {
      ev <- evaluate(result$st$beta)
      co[i,] <- result$st$beta; va[i,] <- result$st$variance[names(base$variance)]
      if (ev$invalid) {
        status[i] <- "prediction_failed"; stages[i] <- "prediction"
        details[i] <- paste(details[i],"Nonfinite population prediction",sep="; ")
        next
      }
      if (k && is.na(ev$j)) status[i] <- "no_feasible_candidate"
      if(ncol(pr)) pr[i,] <- ev$pred
      op[i,] <- ev$opt; selected[i] <- ev$j
    }
  }
  accepted <- status %in% c("ok","no_feasible_candidate","prediction_failed"); feasible <- accepted & !is.na(selected)
  all_attempts <- rep(TRUE,B)
  diagnostics <- rbind(.mix_mixed_boot_rate(accepted,all_attempts,"accepted_refit"),
    .mix_mixed_boot_rate(status=="refit_failed",all_attempts,"refit_failed"),
    .mix_mixed_boot_rate(status=="nonconverged",all_attempts,"nonconverged"),
    .mix_mixed_boot_rate(status=="prediction_failed",all_attempts,"prediction_failed"),
    .mix_mixed_boot_rate(singular %in% TRUE,accepted,"singular_given_accepted"),
    if(k) .mix_mixed_boot_rate(feasible,accepted,"feasible_given_accepted") else NULL,
    if(k) .mix_mixed_boot_rate(feasible,all_attempts,"feasible_given_attempted") else NULL)
  enough <- mean(accepted)>=min_success
  if (!enough) .mix_warn("Accepted refit fraction below min_success; intervals suppressed.")
  if (k && sum(feasible)<2L) .mix_warn("Fewer than two feasible optima; optimum intervals unavailable.")
  summarize <- function(mat,est,kind) {
    if (!ncol(mat)) return(NULL)
    a <- (1-level)/2
    vv <- t(vapply(seq_len(ncol(mat)),function(j) {
      z <- mat[,j]; z <- z[is.finite(z)]
      if (!enough || length(z)<2L) return(c(length(z),NA_real_,NA_real_,NA_real_))
      c(length(z),stats::sd(z),stats::quantile(z,c(a,1-a),names=FALSE))
    },numeric(4)))
    data.frame(estimand=kind,term=colnames(mat),estimate=as.numeric(est),n=vv[,1],std_error=vv[,2],lower=vv[,3],upper=vv[,4],row.names=NULL)
  }
  intervals <- rbind(summarize(co,base$beta,"fixed_coefficient"),summarize(va,base$variance,"variance_covariance"),summarize(pr,e0$pred,"population_mean"),if(k) summarize(op,e0$opt,"finite_optimum") else NULL)
  count <- if(k) tabulate(selected[feasible],nbins=k) else integer()
  selection <- if(k) data.frame(candidate_id=seq_len(k),count=count,frequency_attempted=count/B,frequency_conditional=if(sum(feasible)) count/sum(feasible) else rep(NA_real_,k)) else NULL
  structure(list(intervals=intervals,coefficient_draws=co,variance_draws=va,prediction_draws=pr,optimum_draws=if(k) op else NULL,
    status=data.frame(replicate=seq_len(B),status=status,singular=singular,detail=details,candidate_id=selected,stage=stages),cluster_draws=source,
    diagnostics=diagnostics,replicate_notes=replicate_notes,workers=workers,
    B=B,successful=sum(accepted),feasible=if(k) sum(feasible) else NA_integer_,feasibility_given_refit=if(k && sum(accepted)) sum(feasible)/sum(accepted) else NA_real_,
    selection=selection,candidates=cand,newdata=nd,reference_candidate=e0$j,method=method,groups=groups,goal=goal,
    response_bounds=response_bounds,target=target,costs=costs,amount=amount,level=level,seed=seed,replicate_seeds=seeds,
    min_success=min_success,spec=object$spec,global_certificate=FALSE),class="mix_mixed_bootstrap")
}
