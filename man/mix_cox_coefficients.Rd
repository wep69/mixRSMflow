\name{mix_cox_coefficients}
\alias{mix_cox_coefficients}
\title{Restricted Cox coefficients in original component coordinates}
\usage{mix_cox_coefficients(object)}
\arguments{\item{object}{Full linear or quadratic Cox mixture fit without process or offset.}}
\description{Maps the free Cox basis to the restricted representation of Cornell (2002), section 6.7.}
\value{List with intercept, linear coefficients, symmetric quadratic matrix, reference and constraint residuals. Coefficients are on the linear predictor scale.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
fcox <- mix_fit("y", d, sp, model = "cox_quadratic", reference = c(.2, .3, .5))
mix_cox_coefficients(fcox)
}
