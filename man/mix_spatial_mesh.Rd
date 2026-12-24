\name{mix_spatial_mesh}
\alias{mix_spatial_mesh}
\title{Build explicit spatial meshes for mixture response visualization}
\usage{
mix_spatial_mesh(object, quantity=c("response","mean_se",
                                    "prediction_variance","desirability"),
  resolution=12L, subdivisions=1L, fixed=NULL, process_values=NULL, offset_value=NULL)
}
\arguments{
\item{object}{A fitted mixture model or multiresponse optimum.}
\item{quantity}{Response, mean standard error or variance on the linear predictor scale, or nominal desirability.}
\item{resolution}{Triangular resolution per fan triangle.}
\item{subdivisions}{Midpoint refinement depth from zero to three.}
\item{fixed}{Named fixed proportions leaving exactly three free components.}
\item{process_values,offset_value}{Fixed prediction settings for a single-response model.}
}
\description{Construct a mesh with explicit triangular or tetrahedral connectivity on a convex feasible polytope.}
\details{The full-dimensional tetrahedral mesh uses a fan from the mean of the extreme vertices and optional midpoint refinements. Slices use original composition units for prediction and normalize only display coordinates. Desirability is nominal, not a map of hard feasibility. Curved and degenerate regions are unsupported.}
\value{A mix_spatial_mesh list of nodes, coordinates, scalar values, connectivity, boundary and specification.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_design(sp, "simplex_lattice", degree = 3)$data
d <- d[rep(seq_len(nrow(d)), each = 2), ]
d$y <- with(d, 2*A + 2*B + 5*C + 4*A*C + 4*B*C) +
  rep(c(-.1, .1), nrow(d)/2)
f <- mix_fit("y", d, sp)
mix_spatial_mesh(f, resolution = 3)$nodes
}
