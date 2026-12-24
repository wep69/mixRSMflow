# Export a bundle of tables and figures

Export existing tables and plots together with RDS data and session
information. Numbered filenames avoid collisions. Keep interactive HTML
assets with their corresponding files.

## Usage

``` r
mix_export_bundle(tables,directory,plots=list(),table_format="html",
plot_format="pdf",width=7,height=6,dpi=300)
```

## Arguments

- tables:

  A mix_table or list of mix_table objects.

- directory:

  Existing output directory; a new subdirectory is created.

- plots:

  Optional list of ggplot or htmlwidget objects.

- table_format:

  Table format except CSV.

- plot_format:

  Static figure format pdf, svg, png or tiff. Widgets use HTML.

- width,height:

  Dimensions in inches.

- dpi:

  Raster resolution.

## Value

Invisibly, the new bundle directory.

## Examples

``` r
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
dest <- mix_export_bundle(list(mix_table(f)), tempdir(),
  plots = list(mix_plot(f, "binary_response")))
list.files(dest)
#> [1] "README.txt"     "figure-001.pdf" "tables.html"    "tables.rds"    
unlink(dest, recursive = TRUE)
```
