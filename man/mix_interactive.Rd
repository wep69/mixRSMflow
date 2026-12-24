\name{mix_interactive}
\alias{mix_interactive}
\title{Interactive conversion of compatible plots}
\usage{
mix_interactive(object,tooltip="all")
}
\arguments{
  \item{object}{A ggplot or Plotly widget.}
  \item{tooltip}{Tooltip fields for ggplotly.}
}
\description{Interactive conversion of compatible plots}
\details{Complex ggplot layers may not translate identically. Inspect before publication.}
\value{A Plotly widget.}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
if (requireNamespace("plotly", quietly = TRUE)) {
  mix_interactive(mix_plot(f, "binary_response"))
}
}
