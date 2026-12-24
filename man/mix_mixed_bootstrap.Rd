\name{mix_mixed_bootstrap}
\alias{mix_mixed_bootstrap}
\title{Bootstrap a Gaussian mixed mixture model}
\usage{
mix_mixed_bootstrap(object, B = 1000L,
  method = c("parametric", "cluster"), groups = NULL,
  newdata = NULL, candidates = NULL,
  goal = c("maximize", "minimize", "target", "cost"),
  target = NULL, response_bounds = c(-Inf, Inf), costs = NULL,
  amount = 1, level = .95, seed = 1L, min_success = .8, workers = 1L)
}
\arguments{
\item{object}{Gaussian \code{mix_fit_mixed} object fitted with lmer.}
\item{B}{Number of attempted replicates (2 to 10000).}
\item{method}{Unconditional parametric simulation or whole-cluster cases bootstrap.}
\item{groups}{For cluster resampling, all simple random-intercept grouping columns, ordered outermost to innermost; IDs must be globally nested.}
\item{newdata}{Optional feasible prediction settings for population means.}
\item{candidates}{Optional finite feasible candidate data frame for reoptimization; process settings must be supplied as columns.}
\item{goal}{Maximize, minimize, target or cost.}
\item{target}{Finite target for target optimization.}
\item{response_bounds}{Lower and upper bounds on the fitted mean.}
\item{costs}{Named nonnegative unit costs for all components, required for cost optimization.}
\item{amount}{Positive total amount for linear ingredient cost.}
\item{level}{Marginal percentile confidence level.}
\item{seed}{Nonnegative integer seed; caller RNG state restored.}
\item{min_success}{Minimum accepted refit fraction for reporting intervals.}
\item{workers}{Number of PSOCK workers (1 to 100); matching installed package required for parallel execution.}
}
\description{Propagates fixed effects and variance-component uncertainty in Gaussian mixed mixture models, with optional finite-support reoptimization of population means.}
\details{Parametric simulation generates new random effects and errors with the original design held fixed. Cluster cases resamples independent outer clusters intact and relabels all nested identifiers; simple globally nested random-intercept grouping columns are required. Choose cluster cases only if independent outer clusters are exchangeable sampling units; for fixed blocks or few blocks prefer the parametric approach under a credible Gaussian model. Singular boundary refits are flagged and retained if converged. Nonconverged or failed refits are excluded and recorded. Nonfinite predictions are flagged separately; accepted coefficient and variance draws are retained. All intervals are marginal percentiles; optimum summaries additionally condition on feasibility. Ties select the first stored candidate. No future-observation intervals, BCa, continuous optimality, GLS, or GLMM are provided. PSOCK execution uses one predetermined seed per replicate. Diagnostics report counts, explicit denominators and binomial Monte Carlo standard errors for replicate event frequencies (not confidence intervals for scientific parameters).}
\value{List of coefficient, variance/covariance, population mean and optional optimum draws, intervals, replicate diagnostics and candidate selection frequencies.}
\examples{
if (requireNamespace("lme4", quietly = TRUE)) {
  sp <- mix_spec(c("A", "B"))
  d <- mix_split_plot_design(sp, list(temp = c(20, 40)), "temp",
    blocks = 8, whole_plot_reps = 2, base_type = "simplex_lattice", degree = 1)$data
  set.seed(81)
  b <- rnorm(max(d$.block)); w <- rnorm(max(d$.whole_plot), sd = .5)
  d$y <- with(d, 2*A + 4*B + .05*temp + b[.block] + w[.whole_plot]) +
    rnorm(nrow(d), sd = .2)
  f <- mix_fit_mixed("y", d, sp, random = "(1|.block)+(1|.whole_plot)",
    model = "scheffe_linear", process = "temp", process_order = 1)
  # Small B for demonstration only.
  bt <- mix_mixed_bootstrap(f, B = 10, method = "parametric", seed = 81)
  bt$diagnostics
}
}
