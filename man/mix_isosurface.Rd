\name{mix_isosurface}
\alias{mix_isosurface}
\title{Extract a piecewise-linear isosurface}
\usage{mix_isosurface(mesh, iso_level)}
\arguments{
\item{mesh}{A volumetric mix_spatial_mesh.}
\item{iso_level}{Finite scalar strictly inside the mesh value range.}
}
\description{Extract triangular level-set facets by marching tetrahedra.}
\details{Plateau tetrahedra are omitted and counted. Coincident triangles are deduplicated using rounded relative coordinates. The level set is approximate for nonlinear models.}
\value{A mix_spatial_mesh of interpolated compositions, Cartesian coordinates and triangles.}
\examples{
sp <- mix_spec(c("A", "B", "C", "D"))
d <- mix_design(sp, "simplex_lattice", degree = 2)$data
d$y <- d$D
f <- mix_fit("y", d, sp, model = "scheffe_linear")
m <- mix_spatial_mesh(f, subdivisions = 1)
mix_isosurface(m, .35)$nodes
}
