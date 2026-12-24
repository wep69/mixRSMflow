\name{mix_symmetric_transform}
\alias{mix_symmetric_transform}
\title{Cornell componentwise symmetric-simplex transformation}
\usage{
mix_symmetric_transform(z, spec, restricted,
  infeasible = c("error", "drop", "report"))
}
\arguments{
\item{z}{Matrix, data frame or vector of unit-sum design coordinates.}
\item{spec}{Mixture specification.}
\item{restricted}{Names of a nonempty proper subset mapped to component bounds.}
\item{infeasible}{Policy: error, drop or report raw rows with flags.}
}
\description{Implements equations 4.66--4.70 of Cornell (2002), section 4.12. No silent clipping or projection is performed.}
\value{List containing mapped data, row diagnostics, design-coordinate bounds and restricted component names.}
\examples{
sp <- mix_spec(c("A","B","C"), lower=c(.1,.2,0), upper=c(.6,.8,.7))
z <- rbind(c(.75,.125,.125), c(.5,.5,0), c(0,.5,.5))
mix_symmetric_transform(z, sp, c("A","B"), infeasible="report")
}
