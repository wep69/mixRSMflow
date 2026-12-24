\name{mix_multi_bootstrap}
\alias{mix_multi_bootstrap}
\title{Joint bootstrap and finite-support multiresponse reoptimization}
\usage{
mix_multi_bootstrap(object, B = 1000L,
  method = c("residual", "parametric", "pairs"), level = .95,
  seed = 1L, workers = 1L)
}
\arguments{
\item{object}{Result of \code{mix_multiopt()}.}
\item{B}{Attempted replicates, from 2 to 100000.}
\item{method}{Residual, parametric or pairs.}
\item{level}{Confidence level.}
\item{seed}{Nonnegative integer seed; caller RNG state restored.}
\item{workers}{Number of PSOCK workers, or one for serial execution.}
}
\description{Resamples aligned response vectors jointly, refits fixed model terms and reoptimizes over the original finite candidate support.}
\details{Requires independent Gaussian linear observations, unit weights and identical source data and row order. Residual and parametric methods require identical design matrices; pairs allows different fixed bases. Parametric covariance is estimated by the residual crossproduct divided by residual degrees of freedom. Residual vectors are centered after leverage adjustment. All constraints, costs, process settings and desirability parameters are held fixed. No-feasible-candidate draws are distinguished from numerical failures. Ties use the first candidate in the stored order. Intervals are marginal percentiles conditional on successful evaluation and, for optimum estimands, a feasible optimum. Selection frequencies are not predictive specification probabilities. No continuous global optimum, BCa, or dependent-data inference is claimed.}
\value{List of coefficient, fixed-mean and optimum draws, intervals, residual covariance, candidate selection frequencies, and replicate status.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("multiresponse", n_rep = 3, seed = 23)
f <- mix_multi_fit(c("quality", "stability"), d, sp, model = "scheffe_linear")
op <- mix_multiopt(f, c(quality="maximize", stability="maximize"),
 list(quality=list(low=0, high=20), stability=list(low=0, high=20)),
 resolution=4, random_candidates=0, compute_pareto=FALSE)
b <- mix_multi_bootstrap(op, B=20, method="parametric")
b$intervals
}
