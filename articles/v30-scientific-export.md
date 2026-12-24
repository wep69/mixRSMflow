# Scientific export and reproducible reporting

[`mix_table()`](https://wep69.github.io/mixRSMflow/reference/mix_table.md)
retains raw results and editorial display separately. Export never
refits a model. Use RDS to preserve the original R objects, including
metadata and nonfinite values. CSV uses 17 significant digits for
ordinary numeric values, but it does not store column types or metadata;
potentially executable text is prefixed by default. Excel stores finite
numeric cells as numbers subject to Excel’s precision limit. Each table
has raw, display and metadata sheets. NA is blank, while Inf, -Inf and
NaN are text in numeric columns. DOCX, HTML, LaTeX and Markdown use the
formatted presentation. LaTeX is a fragment requiring a suitable
document preamble; wide tables may need manual layout.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B"))
d <- data.frame(A=rep(seq(0,1,length.out=5),each=3)); d$B <- 1-d$A
d$y <- 2*d$A+4*d$B+3*d$A*d$B+rep(c(-.1,0,.1),5)
f <- mix_fit("y",d,sp)
tabs <- list(mix_table(f,"anova",language="pt"),mix_table(f,"coefficients",language="pt"))
report <- mix_report(f,tables=tabs,language="pt",auto_optimize=FALSE,include_session=FALSE)
```

``` r

mix_export_table(tabs, "tables.html")
mix_export_table(tabs, "tables.xlsx") # openxlsx
mix_export_table(tabs, "tables.docx") # officer + flextable
mix_export_table(tabs, "tables.tex")
mix_export_table(tabs, "tables.rds")
mix_export_table(tabs[[1]], "anova.csv")
mix_as_table(tabs[[1]], "gt")
mix_report(f, "report.qmd", format="quarto", tables=tabs, auto_optimize=FALSE)
mix_report(f, "report.docx", format="docx", tables=tabs, auto_optimize=FALSE)
mix_export_bundle(tabs, tempdir(), plots=list(mix_plot(f,"binary_response")))
```

The QMD file is source for rendering with Quarto, not a rendered
document. DOCX and PDF reports use R Markdown and Pandoc; PDF also
requires LaTeX. The HTML report contains actual tables rather than a
preformatted Markdown dump. Unavailable sections are recorded. For
reports containing only previously computed decisions, set
`auto_optimize=FALSE`. Optional package installation, device rendering,
document layout and round-trip tests are local validation gates. Keep
interactive HTML assets together with the bundle. English and Portuguese
headings are supported; original component and response names and
supplied table language are retained.
