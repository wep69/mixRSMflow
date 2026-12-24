#' Restricted Cox coefficients in the original component coordinates
#'
#' @param object Full linear or quadratic Cox mixture fit without process or offset.
#' @return List of intercept, linear coefficients, symmetric quadratic matrix and reference.
#' @details The free basis is mapped to the constrained representation of Cornell
#' (2002), section 6.7. The linear coefficients satisfy s'b=0 and B s=0.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' fcox <- mix_fit("y", d, sp, model = "cox_quadratic", reference = c(.2, .3, .5))
#' mix_cox_coefficients(fcox)
#' @export
mix_cox_coefficients <- function(object) {
  if(!inherits(object,"mix_fit") || !object$model %in% c("cox_linear","cox_quadratic") ||
     length(object$process) || !is.null(object$offset) || !identical(object$active_terms,object$full_basis_names))
    .mix_stop("Requires a full linear or quadratic Cox fit without process variables or offsets.")
  sp <- object$spec; q <- sp$q; k <- q-1L
  s <- as.numeric(object$basis_args$reference %||% sp$center)
  A <- cbind(diag(k),-s[seq_len(k)]/s[q]); b <- object$coefficients
  Q <- matrix(0,k,k)
  if(object$model=="cox_quadratic") {
    diag(Q) <- b[1L+k+seq_len(k)]
    if(k>=2L) {
      cmb <- utils::combn(k,2L)
      for(j in seq_len(ncol(cmb))) { i <- cmb[1L,j]; h <- cmb[2L,j]; Q[i,h] <- Q[h,i] <- b[1L+2L*k+j]/2 }
    }
  }
  lin <- drop(crossprod(A,b[1L+seq_len(k)])); names(lin) <- sp$components
  B <- crossprod(A,Q%*%A); dimnames(B) <- list(sp$components,sp$components)
  names(s) <- sp$components
  list(intercept=unname(b[1L]),linear=lin,quadratic=B,reference=s,
       linear_constraint=sum(s*lin),quadratic_constraint=drop(B%*%s),scale="linear predictor")
}

#' Test and evaluate linear restrictions on mixture coefficients
#'
#' @param object Full rank Gaussian identity mixture fit with residual degrees of freedom.
#' @param C Numeric full row rank contrast matrix, columns in fitted coefficient order;
#'   named columns are aligned to the fitted coefficients.
#' @param rhs Numeric vector of hypothesized values; scalar recycled.
#' @param integration Optional data frame of evaluation compositions/process settings.
#' @param integration_weights Optional nonnegative integration weights.
#' @return Joint F test, restricted coefficient estimates and covariance, and optional
#'   plug-in integrated MSE comparison following Cornell (2002), section 5.5.
#' @details The IMSE calculation assumes the unrestricted model is correctly specified.
#'   Estimated squared bias uses unrestricted fitted coefficients; it is a plug-in
#'   criterion, not independent validation or unbiased risk estimation.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_design(sp, "simplex_lattice", degree = 3)$data
#' d <- d[rep(seq_len(nrow(d)), each = 2), ]
#' d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
#'   rep(c(-.1, .1), nrow(d)/2)
#' f <- mix_fit("y", d, sp)
#' C <- matrix(as.numeric(names(coef(f)) == "A:B"), nrow = 1)
#' mix_linear_hypothesis(f, C)$test
#' @export
mix_linear_hypothesis <- function(object,C,rhs=0,integration=NULL,integration_weights=NULL) {
  if(!inherits(object,"mix_fit") || object$engine!="lm" || !is.finite(object$dispersion) || object$dispersion<=0 || object$df_residual<=0)
    .mix_stop("Requires a Gaussian identity fit with positive residual variance.")
  b <- object$coefficients; p <- length(b); C <- as.matrix(C)
  if(!is.numeric(C) || !nrow(C) || ncol(C)!=p || any(!is.finite(C))) .mix_stop("Invalid contrast matrix.")
  if(!is.null(colnames(C))) {
    if(anyDuplicated(colnames(C)) || !setequal(colnames(C),names(b))) .mix_stop("Contrast columns must match fitted terms.")
    C <- C[,names(b),drop=FALSE]
  }
  r <- nrow(C)
  if(qr(C)$rank!=r) .mix_stop("Contrast rows must be independent.")
  if(!is.numeric(rhs) || !length(rhs) || !length(rhs)%in%c(1L,r) || any(!is.finite(rhs))) .mix_stop("Invalid rhs.")
  rhs <- rep(rhs,length.out=r)
  V <- object$vcov; CV <- C%*%V; S <- CV%*%t(C)
  L <- t(solve(S,CV)); d <- drop(C%*%b-rhs)
  br <- b-drop(L%*%d); names(br) <- names(b)
  Vr <- V-L%*%CV; Vr <- (Vr+t(Vr))/2
  f <- drop(crossprod(d,solve(S,d)))/r
  out <- list(test=data.frame(F=f,df1=r,df2=object$df_residual,p_value=stats::pf(f,r,object$df_residual,lower.tail=FALSE)),
              coefficients=br,vcov=Vr,unrestricted=b,contrast=C,rhs=rhs)
  if(!is.null(integration)) {
    Z <- .mix_new_basis(object,integration)
    w <- integration_weights %||% rep(1,nrow(Z))
    if(!is.numeric(w) || length(w)!=nrow(Z) || any(!is.finite(w)|w<0) || sum(w)<=0) .mix_stop("Invalid integration weights.")
    w <- w/sum(w)
    vf <- sum(w*rowSums((Z%*%V)*Z)); vr <- sum(w*rowSums((Z%*%Vr)*Z))
    bias2 <- sum(w*drop(Z%*%(br-b))^2)
    out$imse <- data.frame(unrestricted=vf,restricted=vr+bias2,variance_restricted=vr,squared_bias_plugin=bias2,improvement=vf-vr-bias2)
  } else if(!is.null(integration_weights)) .mix_stop("Integration weights require integration data.")
  out
}
