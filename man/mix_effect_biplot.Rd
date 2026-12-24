\name{mix_effect_biplot}
\alias{mix_effect_biplot}
\title{Component-effect biplot following Cornell}
\usage{
mix_effect_biplot(object, reference=NULL, directions=NULL,
                  language=c("en","pt"), plot=TRUE)
}
\arguments{
  \item{object}{A mix_multi_fit with complete unweighted Gaussian linear Scheffe models.}
  \item{reference}{Feasible common reference composition.}
  \item{directions}{Named maximize/minimize response directions.}
  \item{language}{en or pt.}
  \item{plot}{Return a ggplot as well.}
}
\description{Component-effect biplot following Cornell}
\details{Uses observed centered Euclidean norms, Cox endpoint contrasts and GH factorization, Cornell (2002), sections 8.11 and 8.12. Rank-one matrices are displayed with zero second axis. Not a PCA of candidate predictions.}
\value{A list with standardized component effects, GH markers, reconstruction, rank, retained squared norm, and optional plot.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
d$z <- with(d, 5*A + 3*B + 2*C) + rep(c(.05, -.05), nrow(d)/2)
mf <- mix_multi_fit(c("y", "z"), d, sp, model = "scheffe_linear")
mix_effect_biplot(mf, plot = FALSE)$effects
}
