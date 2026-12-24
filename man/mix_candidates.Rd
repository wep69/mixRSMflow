\name{mix_candidates}
\alias{mix_candidates}
\title{Generate feasible candidates in a mixture polytope}
\usage{
mix_candidates(spec, resolution = 12L, random_n = 0L,
               face_dimensions = NULL, burnin = 100L, thin = 5L,
               seed = 1L, max_candidates = 1000000L)
}
\arguments{
\item{spec}{Polytope mixture specification.}
\item{resolution}{Positive integer number of subdivisions.}
\item{random_n}{Number of hit-and-run draws.}
\item{face_dimensions}{Optional dimensions of faces whose vertex averages are included.}
\item{burnin}{Number of discarded transitions.}
\item{thin}{Transitions between saved draws.}
\item{seed}{Random seed; caller RNG state is restored.}
\item{max_candidates}{Allocation limit before deduplication.}
}
\description{Generate candidates using vertices, center-to-vertex segments, mapped classical lattice, optional face averages and hit-and-run in the affine hull.}
\details{Random draws are correlated and only approximately uniform after burn-in. The combined set is not a uniform integration sample. Lattice inclusion is subject to the allocation limit.}
\value{Data frame of unique feasible mixtures with candidate metadata.}
\examples{
sp <- mix_spec(c("A", "B", "C"), lower = c(.2, 0, 0), upper = c(.2, 1, 1))
mix_candidates(sp, resolution = 4, random_n = 10)
}
