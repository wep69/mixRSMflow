#' Fit a mixture-amount polynomial
#' @param response Response column name.
#' @param data Data frame or mix_design with positive total amounts.
#' @param spec Mixture specification.
#' @param amount Name of the total amount column.
#' @param model Mixture basis.
#' @param order Degree of the amount polynomial (1 or 2).
#' @param ... Additional arguments to mix_fit().
#' @return A mix_fit object with amount metadata. Amount is in the supplied units.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- expand.grid(A = seq(0, 1, length.out = 5), amount = c(1, 2, 3), rep = 1:2)
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B + amount*(A + 2*B)) +
#'   ifelse(d$rep == 1, -.1, .1)
#' f <- mix_fit_amount("y", d, sp, amount = "amount", order = 1)
#' coef(f)
#' @export
mix_fit_amount <- function(response, data, spec=NULL, amount=".amount", model="scheffe_quadratic", order=2L, ...) {
  dat <- .mix_extract_data(data)
  if (!is.character(amount) || length(amount)!=1L || !amount %in% names(dat) ||
      !is.numeric(dat[[amount]]) || any(!is.finite(dat[[amount]]) | dat[[amount]]<=0)) .mix_stop("Amount must be a positive numeric column; zero-dose controls need a separate model.")
  if (length(order)!=1L || !is.numeric(order) || !is.finite(order) || !order %in% c(1,2)) .mix_stop("order must be 1 or 2.")
  if (length(unique(dat[[amount]])) <= order) .mix_stop("Insufficient distinct amount levels for requested order.")
  out <- mix_fit(response, data, spec, model=model, process=amount, process_order=order, mixture_process=TRUE, ...)
  out$amount <- list(column=amount, order=order, range=range(dat[[amount]]))
  out
}

#' Construct replicated whole plots in complete blocks
#' @param spec Mixture specification.
#' @param process Named list of numeric process levels.
#' @param hard_to_change Names of hard-to-change variables.
#' @param blocks Number of complete independent blocks.
#' @param whole_plot_reps Independent whole plots per hard-setting within block.
#' @param base_type Mixture design type.
#' @param degree Lattice degree.
#' @param randomize Randomize whole plots within blocks and subplots within whole plots.
#' @param seed Random seed; caller RNG state is restored.
#' @return A mix_design with globally unique whole-plot IDs and within-plot subplot IDs.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_split_plot_design(sp, list(temp = c(20, 40)), "temp",
#'   blocks = 3, whole_plot_reps = 2, seed = 2)
#' head(d$data)
#' @export
mix_split_plot_design <- function(spec, process, hard_to_change, blocks=2L, whole_plot_reps=1L,
                                  base_type="simplex_centroid", degree=2L, randomize=TRUE, seed=1L) {
  blocks <- .mix_count(blocks,"blocks",minimum=1L)
  whole_plot_reps <- .mix_count(whole_plot_reps,"whole_plot_reps",minimum=1L)
  if (!length(hard_to_change) || anyDuplicated(hard_to_change) || !all(hard_to_change %in% names(process))) .mix_stop("Invalid hard_to_change variables.")
  d <- mix_design(spec,"split_plot",process=process,hard_to_change=hard_to_change,base_type=base_type,degree=degree,randomize=FALSE)
  if (nrow(d$data)*as.double(blocks)*whole_plot_reps > 1000000) .mix_stop("Replicated design exceeds one million runs.")
  had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had) old <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  on.exit(if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv),add=TRUE)
  set.seed(seed)
  groups <- split(d$data,d$data$.whole_plot); out <- list(); k <- 0L
  for(b in seq_len(blocks)) {
    ids <- rep(seq_along(groups),each=whole_plot_reps)
    if(randomize) ids <- ids[sample.int(length(ids))]
    for(j in ids) {
      z <- groups[[j]]; k <- k+1L
      if(randomize) z <- z[sample.int(nrow(z)),,drop=FALSE]
      z$.block <- b; z$.whole_plot <- k; z$.subplot <- seq_len(nrow(z)); out[[k]] <- z
    }
  }
  dat <- do.call(rbind,out); rownames(dat)<-NULL; dat$.run<-seq_len(nrow(dat))
  .mix_design_object(dat,spec,"replicated_split_plot",list(blocks=blocks,whole_plot_reps=whole_plot_reps,hard_to_change=hard_to_change,randomized=randomize,seed=seed))
}

#' Extract mixed-model variance components and fit diagnostics
#' @param object A mix_fit_mixed object.
#' @return List of variance/covariance components, singularity and convergence information.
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
#'   mix_variance_components(f)$components
#' }
#' @export
mix_variance_components <- function(object) {
  if (!inherits(object,"mix_fit_mixed")) .mix_stop("A mix_fit_mixed object is required.")
  list(components=as.data.frame(lme4::VarCorr(object$fit)), singular=lme4::isSingular(object$fit),
       convergence=object$fit@optinfo$conv, residual_scale=stats::sigma(object$fit),
       family=if(is.null(object$family)) "Gaussian" else object$family$family)
}
