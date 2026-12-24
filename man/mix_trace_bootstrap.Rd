\name{mix_trace_bootstrap}
\alias{mix_trace_bootstrap}
\title{Shared-resample confidence bands for component traces}
\usage{
mix_trace_bootstrap(object, components = NULL, type = c("cox", "piepel"),
  reference = NULL, n = 101L, process_values = NULL, offset_value = NULL,
  B = 1000L, method = c("residual", "parametric", "pairs"),
  interval = c("percentile", "bca"), level = .95, seed = 1L,
  workers = 1L, min_success = .9)
}
\arguments{
\item{object}{Independent Gaussian identity mixture fit.}
\item{components}{Unique component names; defaults to all.}
\item{type}{Cox or Piepel directions.}
\item{reference}{Fixed feasible reference composition.}
\item{n}{Requested points per trace; the reference is always included.}
\item{process_values}{Fixed named process settings.}
\item{offset_value}{Known constant offset, required for offset models.}
\item{B}{Number of attempted refits; at least 100. Recommend 2000 or more.}
\item{method}{Residual, parametric or pairs resampling.}
\item{interval}{Pointwise percentile or BCa; BCa requires pairs.}
\item{level}{Confidence level.}
\item{seed}{Integer seed.}
\item{workers}{Number of PSOCK workers.}
\item{min_success}{Minimum fraction of successful refits required for inference.}
}
\description{Constructs confidence intervals and bands for mean responses and effects relative to a fixed reference using common bootstrap coefficient draws for all requested component traces.}
\details{Simultaneous bands use an approximate bootstrap maximum absolute standardized deviation with standard deviations estimated from the same draws. Coverage is defined over the finite supplied grid and all requested components separately for the mean and effect families, not jointly over both families. These are not prediction bands or continuous-domain guarantees. Pointwise BCa intervals may be unavailable when the delete-one jackknife is singular or tail resolution is insufficient. Fixed reference contrasts have zero uncertainty. Inference is conditional on the selected model, reference and process settings. Correlated observations, mixed models and GLMs are not supported.}
\value{A list of class \code{mix_trace_bootstrap} containing a long-format table, trace geometry, shared coefficient draws and refit failure records in \code{bootstrap}, critical values, band status and audit metadata.}
\examples{
sp <- mix_spec(c("A","B","C"))
d <- mix_demo_data("mixture", n_rep=3, seed=2)
f <- mix_fit("response",d,sp)
b <- mix_trace_bootstrap(f,n=11,B=100,seed=12)
head(b$table)
}
