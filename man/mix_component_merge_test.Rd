\name{mix_component_merge_test}
\alias{mix_component_merge_test}
\title{Test exact aggregation restrictions for two components}
\usage{
mix_component_merge_test(object,components)
}
\arguments{
  \item{object}{Full independent Gaussian Scheffe linear or quadratic fit without process variables.}
  \item{components}{Two distinct component names.}
}
\description{Test exact aggregation restrictions for two components}
\details{Tests equality of linear coefficients, zero mutual quadratic coefficient, and equality of quadratic interactions with all remaining components. These imply dependence on their sum only, throughout the simplex. Failure to reject is not evidence of practical equivalence. No automatic refit or component removal is performed.}
\value{Joint F test and restricted coefficients/covariance, as in mix_linear_hypothesis.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
mix_component_merge_test(f, c("A", "B"))$test
}
