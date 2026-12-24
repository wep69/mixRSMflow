# Component-effect biplots and publication graphics

Cornell (2002), sections 8.11–8.12, uses the adjusted component-effect
matrix, not the PCA of predictions. Standardize each observed response
by its centered Euclidean norm, optionally reverse its sign for
minimization, then calculate the difference between fitted values at the
feasible endpoints of each Cox direction. The GH factorization uses the
first two left singular vectors and the first two right singular vectors
multiplied by singular values. Their inner products approximate the
adjusted effects. The retained squared norm is a
goodness-of-approximation statistic, not explained response variance.
Signs of singular vectors are arbitrary; tied singular subspaces may
rotate. Do not interpret arrow angles as correlations without checking
column centering and approximation quality.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C"),lower=.1)
d <- mix_design(sp,"simplex_lattice",degree=2)$data; d <- rbind(d,d)
set.seed(109)
d$quality <- 2*d$A+4*d$B+3*d$C+rnorm(nrow(d),sd=.1)
d$cost <- 5*d$A+d$B+2*d$C+rnorm(nrow(d),sd=.1)
mf <- mix_multi_fit(c("quality","cost"),d,sp,model="scheffe_linear")
b <- mix_effect_biplot(mf,directions=c(quality="maximize",cost="minimize"),language="pt")
b$effects
```

    ##       quality       cost
    ## A -0.66502967 -0.7523515
    ## B  0.64008684  0.5201854
    ## C  0.02494282  0.2321662

``` r

b$quality
```

    ## [1] 1

``` r

mix_plot(b)
```

![](v24-publication-biplots_files/figure-html/unnamed-chunk-1-1.png)

The original
[`mix_biplot()`](https://wep69.github.io/mixRSMflow/reference/mix_biplot.md)
remains a prediction PCA; the two displays answer different questions.
For the GH method use full unweighted Gaussian linear Scheffe fits with
common observation rows, no process or offset. A constant observed
response or zero-rank matrix is rejected. Rank-one effects have a zero
second axis. A reference at a pure vertex may make Cox directions
undefined. The effect matrix need not be column-centered in a
constrained region. Cornell’s printed equation 8.82 has a likely sign
error in the first row, second column; see the independent benchmark and
audit.

``` r

p <- mix_plot(b) + mix_graphics_theme(base_size=11)
mix_export_plot(p,"biplot.pdf")
mix_export_plot(p,"biplot.tiff",dpi=600)
# optional: plotly and htmlwidgets
w <- mix_interactive(p)
mix_export_plot(w,"biplot.html",selfcontained=FALSE)
```

Non-self-contained HTML must be distributed with its adjacent assets
directory. Self-contained HTML requires Pandoc. Static base surfaces use
`mix_plot(file=...)`. Plotly conversions are not guaranteed to preserve
all complex layers, labels or arrows; inspect interactively and in
exported files. Use manual scales with
[`mix_graphics_palette()`](https://wep69.github.io/mixRSMflow/reference/mix_graphics_palette.md)
for categorical or sequential colour choices; add shape or line type for
accessibility. Do not replace a ternary theme with a generic Cartesian
theme without inspecting the result.
