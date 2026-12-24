# The null model is constant only if the design matrix spans the constant vector.
.mix_has_constant <- function(X,w=rep(1,nrow(X))) {
  a <- sqrt(w); q <- qr(X*a)
  sqrt(sum(qr.resid(q,a)^2)) <= 1e-8*sqrt(sum(a^2))
}

#' ANOVA and pure-error/lack-of-fit decomposition for mixture models
#'
#' @param object A `mix_fit` object.
#' @param replicate_by Optional columns defining replicated design points. By default,
#'   mixture components plus process variables are used.
#' @return Data frame containing regression, residual, lack-of-fit, pure-error, and total components.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 3, seed = 8)
#' fit <- mix_fit("response", d, sp, model = "scheffe_quadratic")
#' mix_anova(fit)
#' @export
mix_anova <- function(object, replicate_by = NULL) {
  if (!inherits(object,"mix_fit")) .mix_stop("mix_anova currently expects a mix_fit object.")
  y <- object$y; n <- length(y)
  if (object$engine != "lm") {
    return(data.frame(source="Residual deviance",df=object$df_residual,
                      SS=object$fit$deviance,MS=NA_real_,F=NA_real_,p_value=NA_real_))
  }
  w <- object$weights; X <- object$X; p <- object$fit$rank
  # Analyze y minus known offset; test whether the constant belongs to the column space.
  z <- y - (object$offset %||% rep(0,n))
  centered <- .mix_has_constant(X,w)
  sse <- sum(w*(y-object$fitted)^2)
  sst <- sum(w*(z-(if(centered) stats::weighted.mean(z,w) else 0))^2)
  ssr <- max(0,sst-sse); df0 <- as.integer(centered)
  dfreg <- p-df0; dfres <- object$df_residual
  if (is.null(replicate_by)) replicate_by <- unique(c(object$spec$components,object$process))
  if (!length(replicate_by) || !all(replicate_by %in% names(object$data)))
    .mix_stop("replicate_by must identify existing design columns.")
  # Exact numeric grouping (17 significant digits) avoids interaction() label rounding.
  keys <- lapply(object$data[replicate_by],function(v) if(is.numeric(v)) sprintf("%.17g",v) else v)
  key <- do.call(interaction,c(keys,list(drop=TRUE,lex.order=TRUE)))
  if (anyNA(key)) .mix_stop("Missing replication identifiers.")
  groups <- split(seq_len(n),key)
  same <- vapply(groups,function(ii) all(X[ii,,drop=FALSE] == X[rep(ii[1],length(ii)),,drop=FALSE]),logical(1))
  if (!all(same)) .mix_stop("Replicate groups contain different model rows.")
  sspe <- sum(vapply(groups,function(ii) sum(w[ii]*(z[ii]-stats::weighted.mean(z[ii],w[ii]))^2),numeric(1)))
  dfpe <- n-length(groups); dflof <- dfres-dfpe
  sslof <- max(0,sse-sspe)
  ms <- function(ss,df) if(df>0) ss/df else NA_real_
  msres <- ms(sse,dfres); msreg <- ms(ssr,dfreg); mspe <- ms(sspe,dfpe); mslof <- ms(sslof,dflof)
  ftest <- function(a,b) if(is.finite(a) && is.finite(b) && b>0) a/b else NA_real_
  fr <- ftest(msreg,msres); fl <- ftest(mslof,mspe)
  prob <- function(f,a,b) if(is.finite(f) && a>0 && b>0) stats::pf(f,a,b,lower.tail=FALSE) else NA_real_
  out <- data.frame(source=c("Regression","Residual","Lack of fit","Pure error","Total"),
    df=c(dfreg,dfres,dflof,dfpe,n-df0),SS=c(ssr,sse,sslof,sspe,sst),
    MS=c(msreg,msres,mslof,mspe,NA_real_),F=c(fr,NA_real_,fl,NA_real_,NA_real_),
    p_value=c(prob(fr,dfreg,dfres),NA_real_,prob(fl,dflof,dfpe),NA_real_,NA_real_))
  attr(out,"total_type") <- if(centered) "centered" else "uncentered"
  out
}

#' Diagnose a fitted mixture model
#'
#' @param object A `mix_fit` object.
#' @param hat_matrix Return the full weighted-space hat matrix (quadratic memory).
#' @return A `mix_diagnostics` object with observation-level and matrix diagnostics.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 2, seed = 9)
#' fit <- mix_fit("response", d, sp)
#' mix_diagnose(fit)
#' @export
mix_diagnose <- function(object,hat_matrix=FALSE) {
  if (!inherits(object,"mix_fit")) .mix_stop("mix_diagnose expects a mix_fit object.")
  X <- object$X; w <- object$working_weights %||% rep(1,nrow(X))
  qX <- qr(X*sqrt(w)); Q <- qr.Q(qX)[,seq_len(qX$rank),drop=FALSE]
  Hdiag <- rowSums(Q^2)
  r <- residuals(object,"pearson")
  p <- ncol(X)
  cook <- if (object$engine=="lm" && is.finite(object$dispersion) && object$dispersion>0)
    ifelse(Hdiag<1-1e-8,w*r^2/object$dispersion*Hdiag/(p*(1-Hdiag)^2),NA_real_) else rep(NA_real_,length(r))
  sv <- svd(X)$d
  cond <- max(sv)/pmax(min(sv),.Machine$double.eps)
  corr <- suppressWarnings(stats::cov2cor(object$vcov))
  obs <- data.frame(.row=seq_along(r),fitted=object$fitted,residual=r,
                    leverage=Hdiag,cooks_distance=cook,
                    standardized_residual=if(object$engine=="lm" && is.finite(object$dispersion) && object$dispersion>0) ifelse(Hdiag<1-1e-8,sqrt(w)*r/sqrt(object$dispersion*(1-Hdiag)),NA_real_) else NA_real_)
  if(object$engine=="lm") {
    df <- object$df_residual; rr <- sqrt(w)*r; ok <- Hdiag<1-1e-8
    deleted <- rep(NA_real_,length(r)); student <- deleted
    if(df>1L && is.finite(object$dispersion)) {
      deleted[ok] <- (df*object$dispersion-rr[ok]^2/(1-Hdiag[ok]))/(df-1L)
      good <- ok & is.finite(deleted) & deleted>0
      student[good] <- rr[good]/sqrt(deleted[good]*(1-Hdiag[good]))
    }
    obs$studentized_deleted <- student
    obs$dffits <- ifelse(ok,student*sqrt(Hdiag/(1-Hdiag)),NA_real_)
    obs$press_residual <- ifelse(ok,r/(1-Hdiag),NA_real_)
  }
  out <- list(observations=obs,condition_number=cond,singular_values=sv,
              coefficient_correlation=corr,rank=qr(X)$rank,p=ncol(X),n=nrow(X),
              warnings=character(),hat_matrix=if(isTRUE(hat_matrix)) tcrossprod(Q) else NULL)
  if (cond > 1e4) out$warnings <- c(out$warnings,"The model matrix is strongly ill-conditioned; inspect the constrained region, parameterization, or design augmentation.")
  class(out)<-"mix_diagnostics"; out
}

#' Compare fitted mixture models without selecting solely by one metric
#'
#' @param ... Two or more `mix_fit` objects.
#' @param criterion Optional ordering criterion: `AIC`, `BIC`, `RMSE`, or `PRESS`.
#' @return Comparison table with model size, fit, prediction, and conditioning metrics,
#' including adjusted R-squared for Gaussian models when defined.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 2, seed = 10)
#' f1 <- mix_fit("response", d, sp, model = "scheffe_linear")
#' f2 <- mix_fit("response", d, sp, model = "scheffe_quadratic")
#' mix_compare(f1, f2, criterion = "PRESS")
#' @export
mix_compare <- function(..., criterion = NULL) {
  fits <- list(...)
  if (!length(fits) || any(!vapply(fits,inherits,logical(1),"mix_fit"))) .mix_stop("All inputs must be mix_fit objects.")
  if (length(fits)>1L && any(!vapply(fits,function(f) identical(f$y,fits[[1]]$y) && identical(f$weights,fits[[1]]$weights) && identical(f$offset,fits[[1]]$offset) && identical(f$family$family,fits[[1]]$family$family) && identical(f$family$link,fits[[1]]$family$link),logical(1))))
    .mix_stop("Models must use the same response observations, weights, offsets, family and link.")
  tab <- do.call(rbind,lapply(seq_along(fits),function(i){
    f<-fits[[i]]; n<-length(f$y); p<-length(f$coefficients); rss<-sum((f$y-f$fitted)^2)
    rmse<-sqrt(mean((f$y-f$fitted)^2)); dg<-mix_diagnose(f)
    h<-dg$observations$leverage
    w <- f$weights; z <- f$y-(f$offset %||% rep(0,n)); rssw <- sum(w*(f$y-f$fitted)^2)
    centered <- .mix_has_constant(f$X,w)
    sst <- sum(w*(z-(if(centered) stats::weighted.mean(z,w) else 0))^2)
    press<-if(f$engine=="lm" && all(h<1-1e-8)) sum(w*((f$y-f$fitted)/(1-h))^2) else NA_real_
    ll <- if(f$engine=="lm" && rssw>0) -n/2*(log(2*pi)+1+log(rssw/n))+sum(log(w))/2 else NA_real_
    aic<-if(f$engine=="lm") -2*ll+2*(p+1) else if(is.finite(f$fit$aic)) f$fit$aic else NA_real_
    bic<-if(f$engine=="lm") -2*ll+log(n)*(p+1) else NA_real_
    r2 <- if(f$engine=="lm" && sst>0) 1-rssw/sst else NA_real_
    adj_r2 <- if(f$engine=="lm" && sst>0 && f$df_residual>0 && n>as.integer(centered))
      1-(rssw/f$df_residual)/(sst/(n-as.integer(centered))) else NA_real_
    pred_r2 <- if(f$engine=="lm" && sst>0) 1-press/sst else NA_real_
    data.frame(id=i,model=f$model,engine=f$engine,n=n,p=p,AIC=aic,BIC=bic,RMSE=rmse,PRESS=press,condition_number=dg$condition_number,R2=r2,R2_adjusted=adj_r2,R2_predicted=pred_r2,R2_type=if(f$engine!="lm") NA_character_ else if(centered) "centered" else "uncentered")
  }))
  if (!is.null(criterion)) {
    criterion<-match.arg(criterion,c("AIC","BIC","RMSE","PRESS")); tab<-tab[order(tab[[criterion]]),,drop=FALSE]
  }
  rownames(tab)<-NULL; tab
}

#' @export
print.mix_diagnostics <- function(x, ...) {
  cat("<mix_diagnostics>\n")
  cat(" Rank:",x$rank,"/",x$p," Condition number:",format(x$condition_number,digits=5),"\n")
  if(length(x$warnings)) cat(paste0(" Warning: ",x$warnings,"\n"))
  print(utils::head(x$observations,10L),row.names=FALSE)
  invisible(x)
}
