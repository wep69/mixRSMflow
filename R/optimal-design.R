.mix_information <- function(X, prior_precision = NULL) {
  M <- crossprod(X)
  if (!is.null(prior_precision)) {
    P <- if (length(prior_precision)==1L) diag(prior_precision,ncol(X)) else as.matrix(prior_precision)
    if(!all(dim(P)==dim(M)) || any(!is.finite(P)) || !isSymmetric(P)) .mix_stop("prior_precision must be finite, symmetric and dimensionally compatible.")
    if(min(eigen(P,symmetric=TRUE,only.values=TRUE)$values) < -1e-12*max(1,max(abs(P)))) .mix_stop("prior_precision must be positive semidefinite.")
    M <- M + P
  }
  M
}

.mix_design_loss <- function(idx, candidate_mats, eval_mats, criterion,
                             prior_precision=NULL, alternative_mats=NULL,
                             alias_mats=NULL, robust="mean") {
  losses <- numeric(length(candidate_mats))
  for (m in seq_along(candidate_mats)) {
    X <- candidate_mats[[m]][idx,,drop=FALSE]
    if (criterion %in% c("BayesD","BayesI")) {
      M <- .mix_information(X, prior_precision)
      C <- tryCatch(chol(M), error=function(e) NULL)
      if (is.null(C)) return(Inf)
      Mi <- chol2inv(C); ld <- 2*sum(log(diag(C)))
    } else {
      fac <- .mix_design_factor(X)
      if (!fac$full_rank) return(Inf)
      Mi <- fac$inverse; ld <- fac$logdet
      M <- crossprod(X)
    }
    if (criterion %in% c("D","BayesD")) losses[m] <- -ld
    else if (criterion == "A") losses[m] <- sum(diag(Mi))
    else if (criterion %in% c("I","BayesI")) {
      F <- eval_mats[[m]]; ew <- attr(F,"integration_weights") %||% rep(1/nrow(F),nrow(F)); A <- crossprod(F*sqrt(ew)); losses[m] <- sum(diag(Mi %*% A))
    } else if (criterion == "G") {
      F <- eval_mats[[m]]; losses[m] <- max(rowSums((F %*% Mi)*F))
    } else if (criterion == "E") {
      losses[m] <- -min(eigen((M+t(M))/2,symmetric=TRUE,only.values=TRUE)$values)
    } else if (criterion == "T") {
      Z <- alternative_mats[[m]][idx,,drop=FALSE]
      P <- X %*% Mi %*% t(X)
      RZ <- Z - P %*% Z
      losses[m] <- -sum(RZ^2)
    } else if (criterion == "Alias") {
      Z <- alias_mats[[m]][idx,,drop=FALSE]
      Aalias <- Mi %*% crossprod(X,Z)
      losses[m] <- sum(Aalias^2)
    } else .mix_stop("Unknown criterion.")
  }
  if(length(losses)==1L) return(losses)
  if(robust=="worst") max(losses) else mean(losses)
}

# Choose an estimable starting design before local or genetic search.
.mix_optimal_start <- function(runs, candidate_mats, allow_replicates, fitness,
                               require_full_rank = TRUE, attempts = 40L) {
  nc <- nrow(candidate_mats[[1L]])
  if (require_full_rank) {
    bases <- lapply(candidate_mats, function(X) {
      a <- qr(t(X), tol=1e-9); a$pivot[seq_len(a$rank)]
    })
    core <- unique(unlist(bases, use.names=FALSE))
    if (length(core) <= runs) {
      pool <- if (allow_replicates) seq_len(nc) else setdiff(seq_len(nc),core)
      k <- runs-length(core)
      idx <- c(core, if(k) pool[sample.int(length(pool),k,replace=allow_replicates)] else integer())
      if(is.finite(fitness(idx))) return(idx)
    }
  }
  for (a in seq_len(attempts)) {
    idx <- sample.int(nc,runs,replace=allow_replicates)
    if(is.finite(fitness(idx))) return(idx)
  }
  NULL
}

# Enumerate unordered exact designs, with a strict budget before allocation.
.mix_exact_search <- function(nc, runs, allow_replicates, fitness, limit=100000L) {
  size <- if(allow_replicates) nc+runs-1 else nc
  count <- choose(size,runs)
  if(!is.finite(count) || count>limit || size>100000 || runs>1000L)
    .mix_stop("Exact enumeration exceeds its safety budget; use exchange or hybrid.")
  best <- Inf; idx <- NULL; evaluated <- 0L
  visit <- function(z) {
    if(allow_replicates) z <- z-seq_along(z)+1L
    v <- fitness(z); evaluated <<- evaluated+1L
    if(is.finite(v) && v<best) {best <<- v; idx <<- z}
    0L
  }
  # combn streams evaluations through FUN; the returned vector is bounded by limit.
  invisible(utils::combn(size,runs,FUN=visit))
  list(idx=idx,loss=best,iterations=1L,evaluations=evaluated,
       termination="enumerated",trace=best,neighborhood="global_discrete")
}

.mix_exchange_search <- function(start_idx, candidate_mats, eval_mats, criterion,
                                 allow_replicates=TRUE, max_iter=25L, trials=200L,
                                 seed=1L, prior_precision=NULL, alternative_mats=NULL,
                                 alias_mats=NULL, robust="mean", neighbors=NULL) {
  set.seed(seed); idx<-start_idx
  best <- .mix_design_loss(idx,candidate_mats,eval_mats,criterion,prior_precision,alternative_mats,alias_mats,robust)
  nc <- nrow(candidate_mats[[1]])
  trace <- best; evaluated <- 1L; termination <- "iteration_limit"
  for(iter in seq_len(max_iter)) {
    improved<-FALSE
    order_runs<-sample.int(length(idx))
    for(pos in order_runs) {
      cand <- if(!is.null(neighbors)) neighbors(idx[pos]) else if(nc<=trials) seq_len(nc) else sample.int(nc,trials)
      if(!allow_replicates) cand<-setdiff(cand,idx[-pos])
      local_best<-best; local_val<-idx[pos]
      for(v in cand) {
        if(v==idx[pos]) next
        prop<-idx;prop[pos]<-v
        val<-.mix_design_loss(prop,candidate_mats,eval_mats,criterion,prior_precision,alternative_mats,alias_mats,robust)
        evaluated <- evaluated+1L
        if(is.finite(val)&&val<local_best-1e-10*max(1,abs(local_best))) {local_best<-val;local_val<-v}
      }
      if(local_val!=idx[pos]) {idx[pos]<-local_val;best<-local_best;improved<-TRUE}
    }
    trace <- c(trace,best)
    if(!improved) {termination <- if(!is.null(neighbors)) "coordinate_stationary" else if(nc<=trials) "exchange_stationary" else "sampled_no_improvement"; break}
  }
  list(idx=idx,loss=best,iterations=iter,evaluations=evaluated,termination=termination,trace=trace,
       neighborhood=if(!is.null(neighbors)) "coordinate_discrete" else if(nc<=trials) "full_exchange" else "sampled_exchange")
}

.mix_ga_search <- function(runs,candidate_mats,eval_mats,criterion,allow_replicates=TRUE,
                           population=40L,generations=60L,seed=1L,prior_precision=NULL,
                           alternative_mats=NULL,alias_mats=NULL,robust="mean",initial=NULL) {
  set.seed(seed);nc<-nrow(candidate_mats[[1]])
  make_one<-function() sample.int(nc,runs,replace=allow_replicates)
  pop<-replicate(population,make_one(),simplify=FALSE)
  fitness<-function(z) .mix_design_loss(z,candidate_mats,eval_mats,criterion,prior_precision,alternative_mats,alias_mats,robust)
  if(!is.null(initial)) pop[[1L]] <- initial
  vals<-vapply(pop,fitness,numeric(1)); trace<-min(vals)
  for(g in seq_len(generations)) {
    elite_n<-max(2L,ceiling(population*0.2)); elite<-pop[order(vals)[seq_len(elite_n)]]
    newpop<-elite
    while(length(newpop)<population) {
      p1<-elite[[sample.int(elite_n,1)]];p2<-elite[[sample.int(elite_n,1)]]
      cut<-if(runs>1L) sample.int(runs-1L,1L) else 1L
      child<-if(runs>1L)c(p1[seq_len(cut)],p2[(cut+1L):runs]) else p1
      if(runif(1)<0.7) child[sample.int(runs,1)]<-sample.int(nc,1)
      if(!allow_replicates && anyDuplicated(child)) child<-sample.int(nc,runs,replace=FALSE)
      newpop[[length(newpop)+1L]]<-child
    }
    pop<-newpop;vals<-vapply(pop,fitness,numeric(1));trace<-c(trace,min(vals))
  }
  j<-which.min(vals);list(idx=pop[[j]],loss=vals[j],iterations=generations,evaluations=population*(generations+1L),termination="generation_limit",trace=trace,neighborhood="genetic")
}

#' Construct exact optimal mixture designs
#'
#' @param spec Mixture specification.
#' @param model Primary model basis or vector of model names for model-robust design.
#' @param runs Number of exact design runs.
#' @param criterion Optimality criterion: D, A, I, G, E, T, Alias, BayesD, or BayesI.
#' @param algorithm `exchange` (sampled), `fedorov` (full point exchanges),
#'   `coordinate` (discrete two-component transfers or one process coordinate),
#'   `ga`, `hybrid`, or `exact` (bounded exhaustive enumeration).
#' @param candidates Optional candidate data frame. If omitted, a feasible grid plus random points is generated.
#' @param evaluation Optional equal-weight evaluation set for I/G. By default I uses independent uniform rejection draws and G uses candidate support.
#' @param resolution Simplex grid resolution.
#' @param random_candidates Additional random feasible candidates.
#' @param process Optional named list of process levels to cross with mixture candidates.
#' @param process_order Process polynomial order.
#' @param mixture_process Include mixture-process interactions.
#' @param allow_replicates Allow replicated exact design points.
#' @param robust `mean` or `worst` aggregation across multiple candidate models.
#' @param prior_precision Prior precision matrix/scalar for BayesD/BayesI linear-normal criteria.
#' @param alternative_model Alternative model for T-optimal discrimination.
#' @param alias_model Higher-order model supplying omitted columns for Alias criterion.
#' @param starts Number of independent starts.
#' @param max_iter Exchange iterations.
#' @param population GA population size.
#' @param generations GA generations.
#' @param seed Random seed.
#' @param exchange_trials Maximum candidate exchanges per position for sampled exchange.
#' @param exact_limit Maximum unordered designs for exhaustive enumeration.
#' @param evaluation_weights Optional nonnegative integration weights for explicit evaluation rows in I or BayesI.
#' @return A `mix_design` with optimality metadata and per-start search diagnostics.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' od <- mix_optimal_design(sp, model = "scheffe_quadratic", runs = 8, criterion = "D",
#'                          algorithm = "exchange", resolution = 5, random_candidates = 20,
#'                          starts = 1, max_iter = 2, seed = 19)
#' od
#' @export
mix_optimal_design <- function(spec,model="scheffe_quadratic",runs,
                               criterion=c("D","A","I","G","E","T","Alias","BayesD","BayesI"),
                               algorithm=c("hybrid","exchange","ga","fedorov","coordinate","exact"),candidates=NULL,evaluation=NULL,
                               resolution=12L,random_candidates=1000L,process=NULL,process_order=2L,
                               mixture_process=FALSE,allow_replicates=TRUE,robust=c("mean","worst"),
                               prior_precision=NULL,alternative_model=NULL,alias_model=NULL,
                               starts=3L,max_iter=20L,population=40L,generations=50L,seed=1L,
                               exchange_trials=200L,exact_limit=100000L,evaluation_weights=NULL) {
  stopifnot(inherits(spec,"mix_spec"));criterion<-match.arg(criterion);algorithm<-match.arg(algorithm);robust<-match.arg(robust)
  runs <- .mix_count(runs,"runs",1L); starts <- .mix_count(starts,"starts",1L,1000L)
  max_iter <- .mix_count(max_iter,"max_iter",1L); population <- .mix_count(population,"population",2L)
  generations <- .mix_count(generations,"generations",1L)
  exchange_trials <- .mix_count(exchange_trials,"exchange_trials",1L)
  exact_limit <- .mix_count(exact_limit,"exact_limit",1L,100000L)
  seed <- .mix_count(seed,"seed",0L,2147480000L)
  if(!is.logical(allow_replicates) || length(allow_replicates)!=1L || is.na(allow_replicates)) .mix_stop("allow_replicates must be TRUE or FALSE.")
  had_seed <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had_seed) old_seed <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had_seed) assign(".Random.seed",old_seed,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  models<-as.character(model)
  if(!length(models) || anyNA(models) || anyDuplicated(models)) .mix_stop("Supply distinct model names.")
  if(!is.null(process) && (!is.list(process) || !length(process) || is.null(names(process)) || anyNA(names(process)) || any(!nzchar(names(process))) || anyDuplicated(names(process)) || any(names(process) %in% c(spec$components,".run")))) .mix_stop("process must be a distinctly named list of process levels.")
  cand<-candidates %||% .mix_candidate_grid(spec,resolution,random_candidates,seed)
  pn <- names(process); pg <- if (!is.null(process)) expand.grid(process,KEEP.OUT.ATTRS=FALSE) else NULL
  cand <- .mix_eval_data(cand,spec,pn,pg)
  cand <- unique(cand[c(spec$components,pn)])
  if(!nrow(cand) || (!allow_replicates && runs>nrow(cand))) .mix_stop("Too few distinct feasible candidates for requested runs.")
  eval <- evaluation
  eval_method <- if (!is.null(eval)) "user_discrete" else if (criterion %in% c("I","BayesI")) "uniform_rejection" else "candidate_support"
  if (is.null(eval)) eval <- if (criterion %in% c("I","BayesI")) .mix_integration_sample(spec,1000L,seed+11L) else cand
  eval <- .mix_eval_data(eval,spec,pn,pg)
  cmats<-lapply(models,function(m)mix_basis(cand,spec,m,process=if(is.null(process))NULL else names(process),process_order=process_order,mixture_process=mixture_process))
  emats<-lapply(models,function(m)mix_basis(eval,spec,m,process=if(is.null(process))NULL else names(process),process_order=process_order,mixture_process=mixture_process))
  if(!is.null(evaluation_weights)) {
    if(!criterion %in% c("I","BayesI") || is.null(evaluation) || (length(pn) && !all(pn %in% names(evaluation)))) .mix_stop("evaluation_weights require I or BayesI and explicit evaluation rows.")
    w <- evaluation_weights
    if(!is.numeric(w) || length(w)!=nrow(eval) || any(!is.finite(w)|w<0) || !any(w>0)) .mix_stop("Invalid evaluation_weights.")
    w <- w/max(w); w <- w/sum(w); eval_method <- "user_weighted"
    emats <- lapply(emats,function(F) {attr(F,"integration_weights") <- w; F})
  }
  need_rank <- !criterion %in% c("BayesD","BayesI")
  if(need_rank && any(vapply(cmats,function(X) ncol(X)>runs || !.mix_design_factor(X)$full_rank,logical(1))))
    .mix_stop("Candidate support or run count cannot estimate at least one requested model.")
  altmats<-aliasmats<-NULL
  if(criterion=="T") {
    if(is.null(alternative_model)).mix_stop("alternative_model is required for T-optimality.")
    altmats<-lapply(seq_along(models),function(i)mix_basis(cand,spec,alternative_model,process=if(is.null(process))NULL else names(process),process_order=process_order,mixture_process=mixture_process))
  }
  if(criterion=="Alias") {
    if(is.null(alias_model)).mix_stop("alias_model is required for Alias criterion.")
    aliasmats<-lapply(seq_along(models),function(i){Z<-mix_basis(cand,spec,alias_model,process=if(is.null(process))NULL else names(process),process_order=process_order,mixture_process=mixture_process);Z[,setdiff(colnames(Z),colnames(cmats[[i]])),drop=FALSE]})
  }
  fitness <- function(z) .mix_design_loss(z,cmats,emats,criterion,prior_precision,altmats,aliasmats,robust)
  best <- list(loss=Inf,idx=NULL); diagnostics <- list()
  # Discrete coordinate moves preserve all but a pair of proportions, or all
  # proportions and all but one process coordinate. No continuous optimum claim.
  coordinates <- as.matrix(cand[spec$components]); pp <- as.matrix(cand[pn])
  neighbors <- if(algorithm=="coordinate") function(j) {
    dx <- rowSums(abs(sweep(coordinates,2L,coordinates[j,],"-"))>spec$tol)
    dz <- if(length(pn)) rowSums(abs(sweep(pp,2L,pp[j,],"-"))>spec$tol) else rep(0L,nrow(cand))
    which((dx<=2L & dz==0L) | (dx==0L & dz<=1L))
  } else NULL
  if(algorithm=="exact") {
    best <- .mix_exact_search(nrow(cand),runs,allow_replicates,fitness,exact_limit)
    diagnostics[[1L]] <- best[names(best)!="idx"]
  } else for(s in seq_len(starts)) {
    set.seed(seed+s-1L)
    init <- .mix_optimal_start(runs,cmats,allow_replicates,fitness,need_rank)
    if(is.null(init)) {diagnostics[[s]] <- list(termination="initialization_failed",loss=Inf); next}
    z <- list(idx=init,loss=fitness(init)); ga <- NULL
    if(algorithm%in%c("ga","hybrid")) {
      ga <- .mix_ga_search(runs,cmats,emats,criterion,allow_replicates,population,generations,seed+s-1L,prior_precision,altmats,aliasmats,robust,initial=init)
      z <- ga
    }
    if(algorithm%in%c("exchange","hybrid","fedorov","coordinate")) {
      z <- .mix_exchange_search(z$idx,cmats,emats,criterion,allow_replicates,max_iter,
              if(algorithm=="fedorov") nrow(cand) else exchange_trials,seed+100L+s,prior_precision,altmats,aliasmats,robust,neighbors=neighbors)
    }
    diagnostics[[s]] <- c(z[names(z)!="idx"],list(ga=if(algorithm=="hybrid") ga[names(ga)!="idx"] else NULL))
    if(is.finite(z$loss)&&z$loss<best$loss)best<-z
  }
  if(is.null(best$idx)).mix_stop("No nonsingular optimal design was found. Increase runs or candidate diversity.")
  X<-cand[best$idx,,drop=FALSE];rownames(X)<-NULL;X$.run<-seq_len(nrow(X))
  .mix_design_object(X,spec,"optimal",list(model=models,criterion=criterion,algorithm=algorithm,
      objective=best$loss,robust=robust,seed=seed,search_diagnostics=diagnostics,termination=best$termination,
      global_discrete_certificate=identical(algorithm,"exact"),candidate_indices=best$idx,candidate_n=nrow(cand),evaluation_n=nrow(eval),evaluation_method=eval_method,evaluation_weights=evaluation_weights,
      process=process,process_order=process_order,mixture_process=mixture_process))
}

#' Evaluate information and prediction-variance properties of a mixture design
#'
#' @param design A `mix_design` or data frame.
#' @param spec Mixture specification when `design` is a data frame.
#' @param model Model basis.
#' @param evaluation Optional prediction-evaluation set.
#' @param resolution Evaluation-grid resolution.
#' @param process Optional process-variable names.
#' @param process_order Process polynomial order.
#' @param mixture_process Include mixture-process interactions.
#' @param reference Optional reference design for relative efficiency calculations.
#' @param integration_n Number of independent uniform rejection draws if evaluation is omitted.
#' @param integration_seed Seed for the independent integration sample.
#' @param g_evaluation Optional separate support for the maximum prediction variance.
#' @param tol Relative singular-value threshold for full rank.
#' @param evaluation_weights Optional nonnegative weights for supplied evaluation rows (no process expansion).
#' @details Measures D, A, I, G and E use normalized information X'X/n. A, I
#' and G are losses (smaller is better); D and E are scores. The
#' unscaled values are returned separately. FDS integrates over evaluation,
#' which is a discrete measure with equal or explicitly supplied weights. VDG
#' summaries use unweighted support. VIF is uncentered (no separate intercept),
#' a basis-dependent diagnostic rather than conventional centered VIF.
#' G is a finite-support approximation, not a certified continuous maximum.
#' @return A `mix_design_evaluation` object containing information criteria, FDS, and VDG data.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)
#' ev <- mix_design_eval(d, model = "scheffe_quadratic", resolution = 8)
#' head(ev$fds)
#' @export
mix_design_eval <- function(design,spec=NULL,model="scheffe_quadratic",evaluation=NULL,resolution=15L,
                            process=NULL,process_order=2L,mixture_process=FALSE,reference=NULL,
                            integration_n=1000L,integration_seed=11L,g_evaluation=NULL,tol=1e-9,evaluation_weights=NULL) {
  if(inherits(design,"mix_design")){spec<-spec%||%design$spec;dat<-design$data}else dat<-as.data.frame(design,check.names=FALSE)
  if(!inherits(spec,"mix_spec")).mix_stop("A mix_spec is required.")
  if(length(tol)!=1L || !is.numeric(tol) || !is.finite(tol) || tol<=0 || tol>=1) .mix_stop("tol must lie in (0,1).")
  dat <- .mix_eval_data(dat,spec,process)
  X<-mix_basis(dat,spec,model,process=process,process_order=process_order,mixture_process=mixture_process)
  fac <- .mix_design_factor(X,tol)
  if(!fac$full_rank).mix_stop("Design is rank deficient for the requested model.")
  p<-fac$p;n<-fac$n;M<-crossprod(X)/n;Mi<-fac$inverse*n
  pg <- if (length(process)) unique(dat[process]) else NULL
  method <- if (is.null(evaluation)) "uniform_rejection" else "user_discrete"
  eval <- .mix_eval_data(evaluation %||% .mix_integration_sample(spec,integration_n,integration_seed),spec,process,pg)
  if(!is.null(evaluation_weights) && (is.null(evaluation) || (length(process) && !all(process %in% names(evaluation)))))
    .mix_stop("evaluation_weights require explicit evaluation rows including all process variables.")
  w <- evaluation_weights %||% rep(1,nrow(eval))
  if(!is.numeric(w) || length(w)!=nrow(eval) || any(!is.finite(w)|w<0) || !any(w>0)) .mix_stop("Invalid evaluation_weights.")
  w <- w/max(w); w <- w/sum(w)
  if(!is.null(evaluation_weights)) method <- "user_weighted"
  G <- .mix_eval_data(g_evaluation %||% evaluation %||% .mix_candidate_grid(spec,resolution,0L,integration_seed),spec,process,pg)
  # Include actual design support in the worst-case search; G efficiency <=1.
  G <- unique(rbind(G[c(spec$components,process)],dat[c(spec$components,process)]))
  F<-mix_basis(eval,spec,model,process=process,process_order=process_order,mixture_process=mixture_process)
  FG<-mix_basis(G,spec,model,process=process,process_order=process_order,mixture_process=mixture_process)
  pv <- .mix_design_variance(F,fac$factor); gpv <- .mix_design_variance(FG,fac$factor)
  ord <- order(pv); ord <- ord[w[ord]>0]
  fds<-data.frame(fraction=cumsum(w[ord]),prediction_variance=pv[ord],scaled_prediction_variance=n*pv[ord])
  Y<-mix_transform(eval[spec$components],spec);radius<-sqrt(rowSums(Y^2))
  br <- unique(stats::quantile(radius,probs=seq(0,1,length.out=11)))
  bins <- if(length(br)<2L) rep(1L,length(pv)) else cut(radius,breaks=br,include.lowest=TRUE,labels=FALSE)
  vdg<-do.call(rbind,lapply(split(pv,bins),function(z)data.frame(n=length(z),mean=mean(z),q50=stats::median(z),q90=stats::quantile(z,.9),max=max(z))))
  measures<-c(D=exp(fac$logdet/p-log(n)),A=sum(diag(Mi)),I=n*sum(w*pv),G=n*max(gpv),E=min(fac$singular_values)^2/n,condition=fac$condition^2)
  raw <- c(D=unname(measures["D"])*n,A=unname(measures["A"])/n,I=sum(w*pv),G=max(gpv),E=unname(measures["E"])*n)
  eff<-NULL
  if(!is.null(reference)){
    # The comparison must use identical evaluation and G support, including both designs.
    rd <- if(inherits(reference,"mix_design")) reference$data else as.data.frame(reference)
    rd <- .mix_eval_data(rd,spec,process)
    G <- unique(rbind(G,rd[c(spec$components,process)]))
    FG <- mix_basis(G,spec,model,process=process,process_order=process_order,mixture_process=mixture_process)
    gpv <- .mix_design_variance(FG,fac$factor); measures["G"] <- n*max(gpv); raw["G"] <- max(gpv)
    r<-mix_design_eval(reference,spec=spec,model=model,evaluation=eval,process=process,process_order=process_order,mixture_process=mixture_process,g_evaluation=G,tol=tol,evaluation_weights=w)
    eff<-c(D=unname(measures["D"]/r$measures["D"]),A=unname(r$measures["A"]/measures["A"]),I=unname(r$measures["I"]/measures["I"]),G=unname(r$measures["G"]/measures["G"]),E=unname(measures["E"]/r$measures["E"]))
  }
  out<-list(measures=measures,unscaled_measures=raw,relative_efficiency=eff,
    absolute_efficiency=c(G=unname(p/measures["G"])),information=M,inverse_information=Mi,
    fds=fds,vdg=vdg,prediction_variance=pv,scaled_prediction_variance=n*pv,
    g_prediction_variance=gpv,evaluation=eval,g_evaluation=G,evaluation_method=method,evaluation_weights=w,
    integration_mc_se=if(method=="uniform_rejection" && !length(process)) n*stats::sd(pv)/sqrt(length(pv)) else NA_real_,
    rank=fac$rank,p=p,n=n,model=model,spec=spec,singular_values=fac$singular_values,condition_design=fac$condition,
    vif_uncentered=stats::setNames(diag(crossprod(X))*diag(fac$inverse),colnames(X)),vdg_weighting="unweighted_support")
  class(out)<-"mix_design_evaluation";out
}

#' @export
print.mix_design_evaluation <- function(x,...) {cat("<mix_design_evaluation>\n");print(round(x$measures,6));if(!is.null(x$relative_efficiency)){cat("Relative efficiencies:\n");print(round(x$relative_efficiency,4))};invisible(x)}

#' Augment an existing design according to an information objective
#'
#' @param design Existing `mix_design`.
#' @param n_new Number of additional runs.
#' @param model Model basis.
#' @param objective `D`, `I`, `G`, or `optimum_uncertainty`.
#' @param fit Optional fitted model required for optimum-focused augmentation.
#' @param resolution Candidate resolution.
#' @param seed Random seed.
#' @param candidates Maximum number of candidate compositions scored per added
#'   run; smaller sets keep the example fast while the default explores more of
#'   the region.
#' @return Augmented `mix_design`.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_centroid")
#' a <- mix_augment(d, n_new = 1, model = "scheffe_quadratic", objective = "D", resolution = 6)
#' nrow(a$data)
#' @export
mix_augment <- function(design,n_new=1L,model="scheffe_quadratic",objective=c("D","I","G","optimum_uncertainty"),fit=NULL,resolution=15L,seed=1L,candidates=2000L) {
  if(!inherits(design,"mix_design")).mix_stop("design must be a mix_design.")
  objective<-match.arg(objective);spec<-design$spec;current<-design$data
  n_new <- .mix_count(n_new,"n_new",1L)
  if(!all(names(current) %in% c(spec$components,".run"))) .mix_stop("Augmentation currently supports only unblocked pure-mixture designs.")
  current <- .mix_eval_data(current,spec)
  rank_trace <- integer(n_new+1L)
  rank_trace[1L] <- .mix_design_factor(mix_basis(current,spec,model))$rank
  cand<-.mix_candidate_grid(spec,resolution,as.integer(candidates),seed)
  eval<-if(objective=="I") .mix_integration_sample(spec,1000L,seed+11L) else cand
  Fo <- NULL
  if(objective=="optimum_uncertainty") {
    if(!inherits(fit,"mix_fit") || !identical(fit$model,model) || !identical(fit$spec,spec) || length(fit$process) || !identical(fit$active_terms,fit$full_basis_names) || length(fit$basis_args)) .mix_stop("Supply a full-basis pure-mixture fit with the same specification and model.")
    opt <- mix_optimize(fit,method="grid",grid_resolution=resolution)
    Fo <- mix_basis(as.data.frame(t(opt$composition)),spec,model)
  }
  # Precompute the evaluation-grid basis once; the objective loop below would
  # otherwise rebuild it for every candidate (thousands of times).
  F<-if(objective%in%c("I","G")) mix_basis(eval,spec,model) else NULL
  for(k in seq_len(as.integer(n_new))){
    scores<-rep(Inf,nrow(cand)); ranks<-integer(nrow(cand))
    for(i in seq_len(nrow(cand))){
      d<-rbind(current[spec$components],cand[i,,drop=FALSE]);X<-mix_basis(d,spec,model);fac<-.mix_design_factor(X);ranks[i]<-fac$rank;if(!fac$full_rank)next
      Mi<-fac$inverse
      if(objective=="D") scores[i]<--fac$logdet
      else if(objective=="I"){scores[i]<-mean(rowSums((F%*%Mi)*F))}
      else if(objective=="G"){scores[i]<-max(rowSums((F%*%Mi)*F))}
      else {
        scores[i]<-drop(Fo%*%Mi%*%t(Fo))
      }
    }
    if(!any(is.finite(scores))) {
      if(max(ranks)<=rank_trace[k]) .mix_stop("No rank-increasing augmentation found.")
      j <- which.max(ranks)
    } else j<-which.min(scores)
    rank_trace[k+1L] <- ranks[j]
    current<-rbind(current[spec$components],cand[j,,drop=FALSE])
  }
  current$.run<-seq_len(nrow(current));.mix_design_object(current,spec,"augmented",list(parent_type=design$type,n_new=n_new,objective=objective,seed=seed,rank_trace=rank_trace,full_rank=tail(rank_trace,1L)==ncol(mix_basis(current,spec,model))))
}
