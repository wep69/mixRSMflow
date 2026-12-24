\name{mix_component_importance}
\alias{mix_component_importance}
\title{Directional component importance on feasible paths}
\usage{
mix_component_importance(object,type=c("cox","piepel"),reference=NULL,n=101L,
    process_values=NULL,offset_value=NULL,level=.95,adjust="holm",
    delta=1e-5,equivalence_margin=NULL)
}
\arguments{
  \item{object}{Independent Gaussian identity mixture fit.}
  \item{type}{Cox or Piepel directions.}
  \item{reference}{Feasible reference composition.}
  \item{n}{Number of grid points per path.}
  \item{process_values}{Fixed named process settings.}
  \item{offset_value}{Known constant offset, required for offset models.}
  \item{level}{Confidence level.}
  \item{adjust}{P-value adjustment method.}
  \item{delta}{Finite-difference step.}
  \item{equivalence_margin}{Optional positive common threshold for absolute local slopes; TOST with adjusted p-values.}
}
\description{Directional component importance on feasible paths}
\details{RMS is the square root of the trapezoidal mean squared departure along a feasible path. Normalized scores are descriptive relative path sensitivity, not variance shares or causal effects. The joint F test uses independent contrast rows only. Local equivalence does not justify removing a component globally.}
\value{List with importance table, slope contrasts, joint test and traces.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
mix_component_importance(f, n = 21)$table
}
