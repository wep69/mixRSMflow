\name{mix_fit_amount}
\alias{mix_fit_amount}
\title{Fit a mixture-amount polynomial}
\usage{
mix_fit_amount(response, data, spec=NULL, amount=".amount",
               model="scheffe_quadratic", order=2L, ...)
}
\arguments{
\item{response}{Response column name.}
\item{data}{Data frame or mixture design.}
\item{spec}{Mixture specification.}
\item{amount}{Positive total amount column.}
\item{model}{Mixture basis.}
\item{order}{Amount polynomial degree, 1 or 2.}
\item{...}{Additional arguments to mix_fit.}
}
\description{Fit a crossed mixture-amount polynomial following the structure of Cornell (2002), section 7.9. Amounts are in supplied units. Zero-dose controls require a separate model.}
\value{A mix_fit object with amount metadata.}
\examples{
sp <- mix_spec(c("A", "B"))
d <- expand.grid(A = seq(0, 1, length.out = 5), amount = c(1, 2, 3), rep = 1:2)
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B + amount*(A + 2*B)) +
  ifelse(d$rep == 1, -.1, .1)
f <- mix_fit_amount("y", d, sp, amount = "amount", order = 1)
coef(f)
}
