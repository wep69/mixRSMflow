\name{mix_bootstrap}
\alias{mix_bootstrap}
\title{Bootstrap coefficients, mean predictions and finite-grid optima}
\usage{
mix_bootstrap(object, B = 1000L, method = c("residual", "parametric", "pairs"),
  level = .95, interval = c("percentile", "bca"), newdata = NULL,
  new_offset = NULL, goal = NULL, target = NULL, seed = 1L, workers = 1L)
}
\arguments{
\item{object}{Gaussian linear mixture fit with positive residual variance.}
\item{B}{Number of attempted replicates (at least two).}
\item{method}{Residual, parametric, or pairs resampling.}
\item{level}{Confidence level.}
\item{interval}{Percentile or BCa.}
\item{newdata}{Optional fixed prediction or optimization candidates.}
\item{new_offset}{Known offsets at new data, if required.}
\item{goal}{Optional maximize, minimize or target objective on the candidate set.}
\item{target}{Target response for target goal.}
\item{seed}{Integer seed; RNG state restored on exit.}
\item{workers}{Number of PSOCK workers, or one for serial execution.}
}
\description{Re-estimates coefficients and optional mean predictions by resampling independent Gaussian linear observations.}
\details{Residual resampling assumes unit weights and uses centered leverage-adjusted residuals. Parametric resampling simulates Gaussian observations with known relative precision weights. Pairs resampling assumes exchangeable independent observations and may lose model rank. BCa is provided only for coefficients and mean predictions with pairs resampling; undefined or tail-resolution-limited intervals are explicitly flagged. Optimum intervals are marginal percentiles over a finite candidate set, not a guarantee of a global continuous optimum. No support for dependent blocks or clusters is claimed.}
\value{A list with interval table, successful draws, replicate counts, failure details, and configuration.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 3)
f <- mix_fit("response", d, sp)
mix_bootstrap(f, B = 20, seed = 12)$intervals
}
