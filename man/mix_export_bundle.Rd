\name{mix_export_bundle}
\alias{mix_export_bundle}
\title{Export a bundle of tables and figures}
\usage{mix_export_bundle(tables,directory,plots=list(),table_format="html",
plot_format="pdf",width=7,height=6,dpi=300)}
\arguments{
\item{tables}{A mix_table or list of mix_table objects.}
\item{directory}{Existing output directory; a new subdirectory is created.}
\item{plots}{Optional list of ggplot or htmlwidget objects.}
\item{table_format}{Table format except CSV.}
\item{plot_format}{Static figure format pdf, svg, png or tiff. Widgets use HTML.}
\item{width,height}{Dimensions in inches.}
\item{dpi}{Raster resolution.}
}
\description{Export existing tables and plots together with RDS data and session information. Numbered filenames avoid collisions. Keep interactive HTML assets with their corresponding files.}
\value{Invisibly, the new bundle directory.}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
dest <- mix_export_bundle(list(mix_table(f)), tempdir(),
  plots = list(mix_plot(f, "binary_response")))
list.files(dest)
unlink(dest, recursive = TRUE)
}
