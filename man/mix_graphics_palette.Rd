\name{mix_graphics_palette}
\alias{mix_graphics_palette}
\title{Publication colour palettes}
\usage{
mix_graphics_palette(n=8L,type=c("categorical","sequential"),option="D")
}
\arguments{
  \item{n}{Number of colours.}
  \item{type}{Categorical or sequential.}
  \item{option}{Viridis palette option.}
}
\description{Publication colour palettes}
\details{Categorical palette has at most eight colours; combine with shapes or line types.}
\value{Character vector of colours.}
\examples{
mix_graphics_palette(3, type = "categorical")
}
