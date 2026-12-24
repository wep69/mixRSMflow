\name{mix_binary_data}
\alias{mix_binary_data}
\title{Evaluate a feasible one-dimensional mixture path}
\usage{
mix_binary_data(object, resolution = 101L, component = NULL,
  interval = c("none", "confidence", "prediction"), level = 0.95,
  process_values = NULL, offset_value = NULL,
  contrast = c("none", "additive", "reference"), reference = NULL)
}
\arguments{
\item{object}{A classical or generalized \code{mix_fit}, or a \code{mix_design}.}
\item{resolution}{Number of equally spaced path points (2 to 10001); a singleton returns one.}
\item{component}{Focal varying component; defaults to the first varying component.}
\item{interval}{Prediction interval type: none, confidence or prediction.}
\item{level}{Pointwise confidence level.}
\item{process_values}{Fixed named process settings; defaults to observed medians.}
\item{offset_value}{Known constant offset required for offset fits.}
\item{contrast}{none, additive (departure from feasible endpoint chord), or reference (difference from reference composition).}
\item{reference}{Focal component value in original units; defaults to midpoint.}
}
\description{Evaluate response predictions and covariance-aware contrasts on a feasible line in original composition coordinates.}
\details{Linear constraints must define a segment or singleton. Confidence and prediction intervals use \code{mix_predict}; prediction intervals require unweighted independent Gaussian observations. Contrasts require Gaussian identity models and use the fitted coefficient covariance; all intervals are pointwise. Endpoint additivity refers to feasible anchors, not necessarily pure ingredients. Process and offset are fixed when predicting. Only matching observations are overlaid on response curves. Residual plots use all observed rows. SE and variance refer to the linear predictor scale.}
\value{List with original compositions, plotting data, observations, geometry and settings.}
\seealso{\code{mix_plot}, \code{mix_predict}, \code{mix_blending_effects}}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
mix_binary_data(f, resolution = 21, interval = "confidence")$grid
}
