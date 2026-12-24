\name{mix_report}
\alias{mix_report}
\title{Create a reproducible scientific mixture-analysis report}
\usage{
mix_report(object,file=NULL,format=c("markdown","html","docx","pdf","quarto"),
                       title="mixRSMflow Scientific Analysis Report",include_session=TRUE,
                       tables=NULL,language=c("en","pt"),digits=4L,auto_optimize=TRUE)
}
\arguments{
  \item{object}{A `mix_fit`, `mix_multi_fit`, or list containing `fit`, `design`, `optimum`, and related artifacts.}
  \item{file}{Output path. If omitted, report text is returned.}
  \item{format}{markdown, html, docx, pdf or quarto (QMD source).}
  \item{title}{Report title.}
  \item{include_session}{Include session information.}
  \item{tables}{Optional additional mix_table objects.}
  \item{language}{Language for headings and generated tables.}
  \item{digits}{Display precision.}
  \item{auto_optimize}{Whether to compute an exploratory grid optimum when absent, for classical fits.}
}
\description{
Create a reproducible scientific mixture-analysis report
}
\details{
This help page is a prebuilt source-snapshot reference. The roxygen2 comments in the R source are authoritative and should be regenerated with roxygen2 during the local release gate.
}
\value{
A mix_report object containing report source, output path, original table objects and unavailable-section diagnostics.
}
\seealso{\code{mix_capabilities()}, the package vignettes, and \code{mix_report()}.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 26)
fit <- mix_fit("response", d, sp)
r <- mix_report(fit, format = "markdown")
r
r2 <- mix_report(fit, format = "html", title = "Exploratory fit", include_session = FALSE)
r3 <- mix_report(list(fit = fit, design = fit$design), format = "markdown")
}
