\name{mix_blending_effects}
\alias{mix_blending_effects}
\title{Additive-departure contrasts for binary and ternary blends}
\usage{
mix_blending_effects(object,anchors=NULL,max_order=3L,process_values=NULL,
    goal=c("maximize","minimize"),level=.95,adjust="holm",B=0L,
    method=c("parametric","residual","pairs"),seed=1L,workers=1L,min_success=.9)
}
\arguments{
  \item{object}{Independent Gaussian identity mixture fit.}
  \item{anchors}{Numeric matrix or data frame with named component columns; rows are feasible reference blends with unique row names. Defaults to pure components, which must be feasible.}
  \item{max_order}{Maximum subset size (2 or 3).}
  \item{process_values}{Fixed named numeric process settings; defaults to observed medians.}
  \item{goal}{Whether larger or smaller responses are desirable.}
  \item{level}{Confidence level.}
  \item{adjust}{P-value adjustment (default Holm).}
  \item{B}{Number of bootstrap refits; zero disables bootstrap, otherwise at least 100.}
  \item{method}{Bootstrap resampling method.}
  \item{seed}{Bootstrap seed.}
  \item{workers}{Number of bootstrap workers.}
  \item{min_success}{Minimum success fraction for bootstrap intervals.}
}
\description{Additive-departure contrasts for binary and ternary blends}
\details{Equal-weight departures compare the predicted response at the barycenter with the mean of the anchor predictions. A ternary additional departure subtracts 4/9 of the sum of the three binary midpoint departures; it isolates the cubic interaction at the centroid for a full Scheffe cubic on pure anchors, but is a general contrast otherwise. Constant known offsets cancel. Labels use Bonferroni simultaneous intervals, not the sign alone. Inference is conditional on a fixed model and anchors.}
\value{List with contrast table, contrast matrix, anchors and optional shared bootstrap results.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
mix_blending_effects(f)$table
}
