\name{mix_estimability}
\alias{mix_estimability}
\title{Assess estimability before conducting a mixture experiment}
\usage{
mix_estimability(design, spec = NULL, model = "scheffe_quadratic",
                 process = NULL, process_order = 2L, mixture_process = FALSE,
                 tol = 1e-9)
}
\arguments{
\item{design}{Mixture design or data frame.}
\item{spec}{Mixture specification for data-frame input.}
\item{model}{Model basis name.}
\item{process}{Numeric process variable names.}
\item{process_order}{Process polynomial order.}
\item{mixture_process}{Include mixture-process interaction terms.}
\item{tol}{Relative rank threshold on column-scaled singular values.}
}
\description{Diagnose numerical rank and whether all model coefficients are jointly estimable.}
\value{List containing rank, parameter and run counts, full rank flag, residual degrees of freedom, scaled condition number and singular values.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
mix_estimability(mix_design(sp, "simplex_lattice", degree = 2))
}
