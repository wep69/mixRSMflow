\name{mix_table}
\alias{mix_table}
\alias{print.mix_table}
\title{Scientific tables for mixture analysis results}
\usage{
mix_table(object, type = "auto", level = .95, digits = 4L, p_digits = 4L,
  language = c("en", "pt"), replicate_by = NULL, criterion = NULL,
  units = NULL, title = NULL, missing = "NA")
\method{print}{mix_table}(x, ...)
}
\arguments{
\item{object}{A mix_design, mix_design_evaluation, mix_fit, mix_diagnostics, or list of comparable mix_fit objects; also structured fits, effect, bootstrap, optimization and conformity results.}
\item{type}{One of auto, design, design_summary, design_quality, anova, coefficients, diagnostics, diagnostic_summary, comparison; or effects, blending, importance, joint_importance, contrast, trace_bootstrap, bootstrap, bootstrap_status, bootstrap_diagnostics, bootstrap_selection, variance_components, variance_bootstrap, optimum, optimum_summary, optimum_interval, near_optimal, desirability, overlay, pareto, compromise, sensitivity, conformity, conformity_marginal, risk_selected, stability, residual_covariance.}
\item{level}{Pointwise coefficient confidence level; existing result intervals retain their original level.}
\item{digits}{Decimal places for display only (0 to 12).}
\item{p_digits}{Decimal places and reporting threshold for p-values (1 to 12).}
\item{language}{English or Portuguese display.}
\item{replicate_by}{Replication columns forwarded to mix_anova.}
\item{criterion}{Optional ordering criterion forwarded to mix_compare.}
\item{units}{Named character vector keyed by raw column names. Units label columns without converting values.}
\item{title}{Optional title.}
\item{missing}{Display token for NA, not NaN or infinity.}
\item{x}{A mix_table object.}
\item{...}{Additional print arguments.}
}
\description{Extract scientific tables without refitting. Separate unrounded numeric data from localized character display, with notes and metadata.}
\details{Gaussian coefficient intervals use pointwise t inference; GLM coefficients use asymptotic normal Wald inference on the link scale. GLM ANOVA requests yield residual deviance, not Gaussian sums of squares. Design-quality measures require a precomputed evaluation so the evaluation support is not silently changed. Structured fixed effects use approximate GLS t inference or asymptotic normal Wald inference for mixed models. Precomputed intervals retain their original level and method; the level argument does not change them. Untyped lists from mix_blending_effects, mix_component_importance, mix_linear_hypothesis and mix_compromise require explicit type. Selection and stability frequencies have distinct denominators. Candidate tables preserve original column names. Export is deferred. No automatic significance lettering or selection is performed.}
\value{A mix_table list with data, display, title, notes, units, type, language, digits, p_digits and metadata. The print method returns the object invisibly.}
\seealso{\code{mix_anova}, \code{mix_diagnose}, \code{mix_compare}, \code{mix_design_eval}}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
tab <- mix_table(f, "coefficients", language = "pt")
tab$data
tab$display
}
