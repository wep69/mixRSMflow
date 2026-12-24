\name{mix_binary_process_data}
\alias{mix_binary_process_data}
\title{Evaluate a binary mixture-process or mixture-amount grid}
\usage{
mix_binary_process_data(object, process = NULL, resolution = 51L,
  process_resolution = 31L, component = NULL, process_range = NULL,
  process_levels = NULL, process_values = NULL, offset_value = NULL,
  quantity = c("response", "mean_se", "prediction_variance", "desirability", "overlay"),
  level = .95)
}
\arguments{
\item{object}{A \code{mix_fit} or \code{mix_multiopt}.}
\item{process}{Numeric process variable to vary; defaults to the sole variable or amount column.}
\item{resolution}{Number of composition points (2 to 301).}
\item{process_resolution}{Number of process points (2 to 301).}
\item{component}{Focal varying component in original units.}
\item{process_range}{Optional increasing endpoints inside common observed ranges.}
\item{process_levels}{Optional strictly increasing numeric levels, replacing the regular grid.}
\item{process_values}{Named fixed settings for every other process variable. Defaults to medians or stored settings.}
\item{offset_value}{Fixed offset for a single response, when required.}
\item{quantity}{Response, mean standard error, mean variance, desirability or overlay.}
\item{level}{Pointwise confidence level used in uncertainty calculations.}
}
\description{Evaluate a fitted model on the Cartesian product of a feasible one-dimensional composition segment and a numeric process range.}
\details{The composition region must be a nondegenerate polytope segment. Predictions use original composition units. Process ranges are marginal; joint observed support and joint composition-process constraints are not guaranteed. Multiresponse maps use stored response criteria, costs, budget and desirability settings; a varied amount updates costs. Overlay is nominal and displayed at evaluated nodes only. Mean uncertainty uses the linear predictor scale, not future-observation variance.}
\value{List with grid, original newdata, path, process settings, observed data and multiresponse prediction, desirability and pass matrices where applicable.}
\seealso{\code{mix_plot}, \code{mix_fit_amount}, \code{mix_multiopt}}
\examples{
sp <- mix_spec(c("A", "B"))
d <- expand.grid(A = seq(0, 1, length.out = 5), amount = c(1, 2, 3), rep = 1:2)
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B + amount*(A + 2*B)) +
  ifelse(d$rep == 1, -.1, .1)
f <- mix_fit("y", d, sp, process = "amount", mixture_process = TRUE)
mix_binary_process_data(f, process = "amount", resolution = 11,
  process_resolution = 5)$grid
}
