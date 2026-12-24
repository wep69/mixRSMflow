\name{mix_design_runs}
\alias{mix_design_runs}
\title{Add independently replicated runs and check compositions}
\usage{
mix_design_runs(design, replicates = 1L, check_points = NULL,
                check_replicates = 1L, randomize = TRUE, seed = 1L)
}
\arguments{
\item{design}{Unblocked pure-mixture design.}
\item{replicates}{Independent runs per original design row.}
\item{check_points}{Optional new feasible compositions.}
\item{check_replicates}{Runs per check composition.}
\item{randomize}{Randomize all run positions.}
\item{seed}{Randomization seed.}
}
\description{Add independent experimental units and explicitly labelled check points to a pure-mixture design.}
\details{Check points are not automatically excluded from fitting. Use explicit subsets for external checks. Blocked and mixture-process designs are unsupported.}
\value{Mixture design with point, replicate, role and run identifiers.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 2)
mix_design_runs(d, 2, c(A = 1/3, B = 1/3, C = 1/3))
}
