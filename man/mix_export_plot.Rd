\name{mix_export_plot}
\alias{mix_export_plot}
\title{Export static or interactive plots}
\usage{
mix_export_plot(object,file,width=7,height=6,dpi=300,selfcontained=FALSE)
}
\arguments{
  \item{object}{A ggplot or htmlwidget.}
  \item{file}{Output PDF, SVG, PNG, TIFF or HTML path.}
  \item{width,height}{Dimensions in inches.}
  \item{dpi}{Raster resolution.}
  \item{selfcontained}{Embed HTML dependencies; requires Pandoc.}
}
\description{Export static or interactive plots}
\details{For non-self-contained HTML, keep the adjacent dependency directory. Native base graphics use mix_plot(file=...).}
\value{Output path, invisibly.}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
path <- tempfile(fileext = ".pdf")
mix_export_plot(mix_plot(f, "binary_response"), path)
file.exists(path)
unlink(path)
}
