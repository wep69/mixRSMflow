\name{mix_optimize}
\alias{mix_optimize}
\title{Optimize a fitted mixture response surface under mixture constraints}
\usage{
mix_optimize(object,goal=c("maximize","minimize","target","cost"),target=NULL,
                         method=c("hybrid","grid","ga"),grid_resolution=30L,
                         random_candidates=5000L,near_tolerance=0.01,seed=1L,
                         process_values=NULL,offset_value=NULL,n_starts=5L,max_iter=12L,
                         line_points=9L,opt_tol=1e-7,costs=NULL,amount=1,
                         response_bounds=c(-Inf,Inf),response_tol=1e-7,level=.95)
}
\arguments{
  \item{object}{A mix_fit object.}
  \item{goal}{maximize, minimize, target, or cost.}
  \item{target}{Target response for goal="target".}
  \item{method}{hybrid, grid, or ga.}
  \item{grid_resolution}{Feasible-grid resolution.}
  \item{random_candidates}{Number of random feasible candidates added to the grid.}
  \item{near_tolerance}{Relative tolerance defining the near-optimal region.}
  \item{seed}{Random seed; caller RNG state is restored.}
  \item{process_values}{Fixed named numeric settings; default observed medians.}
  \item{offset_value}{Fixed known offset for offset fits.}
  \item{n_starts}{Number of distinct feasible starting candidates for hybrid refinement.}
  \item{max_iter}{Maximum refinement sweeps per start or GA generations.}
  \item{line_points}{Number of sampled points per chord (hybrid).}
  \item{opt_tol}{Numerical refinement tolerance.}
  \item{costs}{Named nonnegative cost per unit of each ingredient; required for cost goal.}
  \item{amount}{Positive total quantity for cost calculation (default one mixture unit, or fixed amount for mix_fit_amount).}
  \item{response_bounds}{Numeric lower and upper limits on fitted mean response.}
  \item{response_tol}{Absolute numerical tolerance for response constraints.}
  \item{level}{Confidence level for conditional mean interval at the selected point.}
}
\description{
Optimize a fitted mean response or ingredient cost subject to mixture constraints.
}
\details{
Hybrid search refines feasible chords from multiple starts. Grid and genetic searches and hybrid refinement are heuristic. No global certificate is supplied. When no starting candidate satisfies response bounds, hybrid searches for a feasible point by reducing the response-bound violation. A response bound concerns the fitted mean, not guaranteed specification compliance. The reported interval is conditional on the selected point, not an interval for the optimum location.
}
\value{A mix_optimum object with composition, prediction, cost when supplied, near-optimal candidates and search diagnostics.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 20)
fit <- mix_fit("response", d, sp)
opt <- mix_optimize(fit, goal = "maximize", method = "grid", grid_resolution = 7,
                    random_candidates = 0)
opt$composition
opt2 <- mix_optimize(fit, goal = "minimize", method = "grid", grid_resolution = 7,
                     random_candidates = 0)
opt2$composition
opt3 <- mix_optimize(fit, goal = "target", target = 6, method = "grid",
                     grid_resolution = 7, random_candidates = 0)
}
