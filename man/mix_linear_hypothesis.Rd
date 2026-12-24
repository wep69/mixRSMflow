\name{mix_linear_hypothesis}
\alias{mix_linear_hypothesis}
\title{Test and evaluate linear restrictions on mixture coefficients}
\usage{mix_linear_hypothesis(object, C, rhs = 0, integration = NULL, integration_weights = NULL)}
\arguments{
\item{object}{Full rank Gaussian identity mixture fit with positive residual variance.}
\item{C}{Numeric full row rank contrast matrix, in fitted coefficient order or with matching column names.}
\item{rhs}{Hypothesized values; scalar recycled.}
\item{integration}{Optional data frame of evaluation settings.}
\item{integration_weights}{Optional nonnegative integration weights.}
}
\description{Joint F test, restricted estimates and optional plug-in integrated mean square error comparison following Cornell (2002), section 5.5.}
\details{The IMSE calculation assumes the unrestricted model is correctly specified. Estimated squared bias is a plug-in quantity, not independently validated risk.}
\value{List with test, coefficients, covariance, contrast, rhs and optional IMSE table.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
C <- matrix(as.numeric(names(coef(f)) == "A:B"), nrow = 1)
mix_linear_hypothesis(f, C)$test
}
