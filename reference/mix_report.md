# Create a reproducible scientific mixture-analysis report

Create a reproducible scientific mixture-analysis report

## Usage

``` r
mix_report(object,file=NULL,format=c("markdown","html","docx","pdf","quarto"),
                       title="mixRSMflow Scientific Analysis Report",include_session=TRUE,
                       tables=NULL,language=c("en","pt"),digits=4L,auto_optimize=TRUE)
```

## Arguments

- object:

  A \`mix_fit\`, \`mix_multi_fit\`, or list containing \`fit\`,
  \`design\`, \`optimum\`, and related artifacts.

- file:

  Output path. If omitted, report text is returned.

- format:

  markdown, html, docx, pdf or quarto (QMD source).

- title:

  Report title.

- include_session:

  Include session information.

- tables:

  Optional additional mix_table objects.

- language:

  Language for headings and generated tables.

- digits:

  Display precision.

- auto_optimize:

  Whether to compute an exploratory grid optimum when absent, for
  classical fits.

## Details

This help page is a prebuilt source-snapshot reference. The roxygen2
comments in the R source are authoritative and should be regenerated
with roxygen2 during the local release gate.

## Value

A mix_report object containing report source, output path, original
table objects and unavailable-section diagnostics.

## See also

[`mix_capabilities()`](https://wep69.github.io/mixRSMflow/reference/mix_capabilities.md),
the package vignettes, and `mix_report()`.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_demo_data("mixture", n_rep = 2, seed = 26)
fit <- mix_fit("response", d, sp)
r <- mix_report(fit, format = "markdown")
r
#> <mix_report> markdown 
#> # mixRSMflow Scientific Analysis Report
#> 
#> Generated: 2026-12-24 03:59:48 UTC
#> 
#> ## Scientific scope
#> 
#> Results are from supplied fitted objects; scientific judgement and model validation remain necessary.
#> 
#> ## Mixture specification
#> 
#> Mixture total: 1
#> 
#> ### Component limits
#> 
#> | component | lower | upper |
#> | --- | --- | --- |
#> | A | 0.0000 | 1.0000 |
#> | B | 0.0000 | 1.0000 |
#> | C | 0.0000 | 1.0000 |
#> 
#> 
#> 
#> ## Model
#> 
#> Response: response
#> 
#> Basis: scheffe&#95;quadratic
#> 
#> ### Model coefficients
#> 
#> | term | estimate | std&#95;error | statistic | df | p&#95;value | conf&#95;low | conf&#95;high |
#> | --- | --- | --- | --- | --- | --- | --- | --- |
#> | A | 4.6647 | 0.1565 | 29.8102 | 14 | &lt; 0.0001 | 4.3291 | 5.0004 |
#> | B | 6.2753 | 0.1565 | 40.1026 | 14 | &lt; 0.0001 | 5.9397 | 6.6109 |
#> | C | 7.1518 | 0.1565 | 45.7038 | 14 | &lt; 0.0001 | 6.8162 | 7.4874 |
#> | A:B | 2.5933 | 0.7212 | 3.5958 | 14 | 0.0029 | 1.0465 | 4.1401 |
#> | A:C | -2.1773 | 0.7212 | -3.0189 | 14 | 0.0092 | -3.7241 | -0.6304 |
#> | B:C | 0.3044 | 0.7212 | 0.4221 | 14 | 0.6794 | -1.2424 | 1.8512 |
#> 
#> Pointwise t intervals; coefficients use the fitted basis and original composition scale.
#> Very small p-values, including numerical underflow to zero, are dis 
#> ...
r2 <- mix_report(fit, format = "html", title = "Exploratory fit", include_session = FALSE)
r3 <- mix_report(list(fit = fit, design = fit$design), format = "markdown")
```
