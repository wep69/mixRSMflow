\name{mix_faces}
\alias{mix_faces}
\title{Enumerate faces of a constrained mixture polytope}
\usage{
mix_faces(spec, dimensions = NULL, max_faces = 50000L,
          max_combinations = 250000L)
}
\arguments{
\item{spec}{Polytope mixture specification.}
\item{dimensions}{Optional nonnegative integer dimensions to return.}
\item{max_faces}{Maximum number of distinct face sets to enumerate.}
\item{max_combinations}{Maximum active sets for vertex enumeration.}
}
\description{Intersects sets of vertices on supporting inequalities and removes duplicate sets. Includes the full region and vertices.}
\details{Centroids are arithmetic means of face vertices, not necessarily uniform-volume centroids. Enumeration may grow exponentially. Curved regions are unsupported.}
\value{List of vertices, face index table, vertex index sets, aligned centroid table and affine dimension.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
mix_faces(sp, dimensions = 1)$centroids
}
