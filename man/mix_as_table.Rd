\name{mix_as_table}
\alias{mix_as_table}
\title{Convert a scientific table to a presentation backend}
\usage{mix_as_table(object,backend=c("flextable","gt"))}
\arguments{
\item{object}{A single mix_table object.}
\item{backend}{Optional presentation backend flextable or gt.}
}
\description{Create an editable presentation object from the formatted display, without changing the raw numerical table.}
\value{A flextable or gt object.}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
if (requireNamespace("flextable", quietly = TRUE)) {
  mix_as_table(mix_table(f), "flextable")
}
}
