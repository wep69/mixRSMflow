\name{mix_binary_decision_data}
\alias{mix_binary_decision_data}
\title{Data for binary optimization and uncertainty graphics}
\usage{
mix_binary_decision_data(object,type,component=NULL,resolution=101L,
  spec=NULL,response=NULL,quantity=NULL,include_cost=FALSE)
}
\arguments{
\item{object}{A compatible optimization, bootstrap, optimum CI or conformity object.}
\item{type}{Binary decision plot type as documented in \code{mix_plot}.}
\item{component}{Focal component, default first varying component.}
\item{resolution}{Evaluation points for nominal response and cost curves.}
\item{spec}{Original mixture specification for legacy bootstrap objects without it.}
\item{response}{Marginal response for conformity, or NULL for joint conformity.}
\item{quantity}{Conformity or stability column.}
\item{include_cost}{Include cost in Pareto dominance on original finite feasible support.}
}
\description{Prepare graphical data in original units on a feasible one-dimensional mixture segment, without refitting or reoptimizing.}
\details{Finite candidate sets are not interpolated. Bootstrap bands are pointwise. Optimum distributions retain the finite solutions only, and their denominator is reported. Pareto membership uses all response objectives and optionally cost, within existing feasible candidates. A bootstrap mean curve requires constant process settings and offset. Legacy objects with unknown offset metadata are labeled as such.}
\value{A list containing path geometry, long plotting data, optional marker, bounds, metadata, plot mode and type.}
\seealso{\code{mix_plot}, \code{mix_binary_data}}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
op <- mix_optimize(f, method = "grid", grid_resolution = 21, random_candidates = 0)
mix_binary_decision_data(op, "binary_optimum")$marker
}
