\name{mix_graphics_theme}
\alias{mix_graphics_theme}
\title{Publication graphics theme}
\usage{
mix_graphics_theme(base_size=11, base_family="sans")
}
\arguments{
  \item{base_size}{Font size in points.}
  \item{base_family}{Installed font family.}
}
\description{Publication graphics theme}
\details{Apply to Cartesian plots; ternary plots have their own geometry-specific theme.}
\value{A ggplot2 theme.}
\examples{
ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
  ggplot2::geom_point() + mix_graphics_theme(base_size = 12)
}
