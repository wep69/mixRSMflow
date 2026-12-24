\name{mix_conformity}
\alias{mix_conformity}
\title{Bootstrap specification conformity and finite-support stability}
\usage{
mix_conformity(object, B = 1000L,
  method = c("parametric", "residual", "pairs"),
  type = c("future", "mean"), min_probability = .95,
  near_tol = .01, pareto = FALSE, include_cost = FALSE,
  seed = 1L, workers = 1L)
}
\arguments{
\item{object}{Result from \code{mix_multiopt()} with at least one explicit finite response specification.}
\item{B}{Attempted bootstrap replicates (2--100000).}
\item{method}{Joint bootstrap method.}
\item{type}{Future computes both mean and future conformity; mean computes only mean conformity.}
\item{min_probability}{Minimum estimated joint conformity for risk selection, between zero and one.}
\item{near_tol}{Absolute near-optimal score tolerance, in desirability or total cost units.}
\item{pareto}{Compute replicate Pareto membership; limited to 500 candidates and 50 million squared-support operations.}
\item{include_cost}{Include cost as a minimized Pareto objective (requires finite costs and Pareto enabled).}
\item{seed}{Nonnegative integer seed; caller RNG state restored.}
\item{workers}{Number of workers for joint refits.}
}
\description{Calculates marginal and joint specification frequencies on the stored candidate support, measures mean and predictive uncertainty, and evaluates optimization stability.}
\details{The requirements of \code{mix_multi_bootstrap()} apply. Future conformity requires a common model matrix and Gaussian residual covariance. It uses a fixed plug-in covariance and adds an independent residual vector to each refitted mean, with common random numbers across candidate locations. It is a model-based approximation for a single new response vector at each candidate, not simultaneous conformity across locations or a process capability guarantee. Mean conformity is a bootstrap frequency, not a posterior probability. Explicit response bounds are applied without numerical slack to the conformity frequencies. Unbounded responses impose no specification. Near-optimal and Pareto frequencies use the original optimization tolerances, budget and minimum desirability, with unconditional frequencies over evaluated refits and conditional frequencies over refits with at least one feasible candidate. Exact optimum selection uses the first tied candidate in stored order. Risk selection replaces deterministic response bounds with the empirical joint probability threshold and retains the budget and nominal minimum desirability; ranking uses the nominal objective. Frequencies and Monte Carlo standard errors condition on evaluated refits, not all attempts. Half-run estimates refer to the first half of evaluated refits; Monte Carlo standard errors at zero or one do not certify certainty. No continuous-domain certificate, coverage guarantee, mixed-model predictive distribution, or covariance-parameter resampling is provided.}
\value{List with candidate map, long-form marginal table, risk-selected rows, risk status, diagnostics and joint bootstrap object. Mean SE is the bootstrap SD; future SD is its quadrature sum with the plug-in residual SD.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep = 3, seed = 23)
f <- mix_multi_fit(c("quality", "stability"), d, sp, model="scheffe_linear")
op <- mix_multiopt(f, c(quality="maximize", stability="maximize"),
 list(quality=list(low=0, high=20), stability=list(low=0, high=20)),
 constraints=list(quality=c(min=0)), resolution=4,
 random_candidates=0, compute_pareto=FALSE)
z <- mix_conformity(op, B=20, pareto=TRUE)
z$map
}
