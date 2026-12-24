\name{mix_export_table}
\alias{mix_export_table}
\title{Export scientific tables}
\usage{mix_export_table(object,file,overwrite=FALSE,safe_csv=TRUE)}
\arguments{
\item{object}{A mix_table or list of mix_table objects.}
\item{file}{Output path with extension csv, xlsx, docx, html, tex, md or rds.}
\item{overwrite}{Allow replacement of an existing file.}
\item{safe_csv}{Prefix potentially executable spreadsheet text with an apostrophe. Disable only for trusted interchange.}
}
\description{Export existing tables without refitting or resampling.}
\details{CSV contains one raw table with 17 significant digits for ordinary numeric columns, decimal point and explicit NA, Inf and NaN tokens. Safe CSV can change text fields; CSV has no type schema. Excel has limited numeric precision and separate raw, display and metadata sheets. Missing numeric cells are blank; nonfinite values other than NA are represented as text. DOCX, HTML, Markdown and LaTeX use display values. LaTeX is a fragment, not a compiled document. RDS preserves the original R objects and their metadata. Optional packages are needed for DOCX and XLSX.}
\value{Invisibly, the output path.}
\examples{
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
path <- tempfile(fileext = ".rds")
tab <- mix_table(f)
mix_export_table(tab, path)
identical(readRDS(path), tab)
unlink(path)
}
