# mixRSMflow 0.10.0.9003 \| 09C

## Implementation

Cornell (2002), 3rd ed., §§8.11–8.12, pp. 496–504, Eqs. 8.68–8.78:
observed centered Euclidean response norms, optional response sign
reversal, feasible Cox endpoint contrasts, GH factorization and retained
squared Frobenius norm.
[`mix_effect_biplot()`](https://wep69.github.io/mixRSMflow/reference/mix_effect_biplot.md)
is distinct from existing prediction PCA
[`mix_biplot()`](https://wep69.github.io/mixRSMflow/reference/mix_biplot.md).
Restricted to full unweighted Gaussian linear Scheffe fits with common
rows, without process or offset. Rank one padded by zero; zero rank
rejected. Numerical rank threshold is returned. Component magnitudes are
Euclidean norms of adjusted effects, not variance shares. Arrow angles
are not automatically interpreted as response correlations.

[`mix_graphics_theme()`](https://wep69.github.io/mixRSMflow/reference/mix_graphics_theme.md),
[`mix_graphics_palette()`](https://wep69.github.io/mixRSMflow/reference/mix_graphics_palette.md)
(eight Okabe–Ito categorical colours; optional viridisLite sequential
palette),
[`mix_interactive()`](https://wep69.github.io/mixRSMflow/reference/mix_interactive.md),
[`mix_export_plot()`](https://wep69.github.io/mixRSMflow/reference/mix_export_plot.md)
and mix_plot biplot/HTML integration. HTML default non-self-contained
with adjacent assets; self-contained requires Pandoc. PDF/SVG vector for
supported static graphics; PNG/TIFF dpi configurable; TIFF LZW. Existing
base/ternary themes preserved. Translation limited to new biplot axes
and existing localized graphics; response names remain user-specified.
Plotly conversion of complex layers is not guaranteed. No claim of exact
graphical parity with rsmFlow (source not available in working
directory).

## Independent benchmark

Python/NumPy script tools/publication_biplot_benchmark_09C.py reads
numerical constants transcribed from Table 8.17, Table 8.18 and Eq.
8.81, uses exact centroid fractions instead of rounded 0.867/0.067/0.067
(sum 1.001), and independently fits standardized responses. Results in
inst/metadata/publication_biplot_benchmark_09C.json. 18/19 checks
passed; strict coefficient agreement within 0.006 failed (max absolute
discrepancy ~0.00832); retained as failure. No tolerance relaxation.
Rounded coefficients and printed D yield singular values 2.074786974 and
0.456473409; refit yields 2.075463411 and 0.457637985, close to Cornell
2.0751 and 0.4577. Eq. 8.82 prints +0.8008 for first row second column;
product of printed D and coefficients gives -0.8000; exact-centroid
refit yields -0.80097092. Likely sign typo, visually verified in PDF
p. 502. The endpoint triples in prose p. 502 also appear inconsistent
with the stated resin lower bound; use feasible trajectories instead. Do
not treat benchmark as runtime test of package.

## Local validation

R/Rscript unavailable. Static scripts run separately. Added tests for
algebra, actual Cornell refit, plotting build and PDF export, optional
HTML asset export. TIFF 300/600 dpi, SVG and HTML rendering require
inspection locally; no golden visual fixtures generated. Full
regression, R CMD check, roxygen2 and pkgdown remain pending.
SCIENTIFIC_PACKAGE_BUILDER not executed directly. Examples are simulated
for agronomy, food science and industrial chemistry. Source snapshot not
an R-built distribution.

References: Cornell, J. A. (2002). Experiments with Mixtures, 3rd ed.,
Wiley. <https://doi.org/10.1002/9781118204221> . HTML export API:
<https://search.r-project.org/CRAN/refmans/htmlwidgets/html/saveWidget.html>
.
