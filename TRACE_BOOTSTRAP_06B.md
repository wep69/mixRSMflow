# Subphase 06B: trace bootstrap, version 0.7.0.9002

Baseline: 0.7.0.9001, subphases 05B–06A. Source implementation, not a
certified release.

## Scientific scope

Cornell (2002), pp. 254–265, sections 5.9.1 and 5.9.2: Cox directions
and Piepel directions in the lower pseudocomponent system. The bootstrap
procedure is an extension, not attributed to Cornell. For a fixed
reference s, use the same coefficient refit for all traces. Mean
estimates are f(x)’ beta + offset; reference-relative effects are
(f(x)-f(s))’ beta for a constant known offset. All paths are generated
by mix_effects(), preserving its feasibility checks and original-unit
displacement. A reference where a requested direction is undefined
requires a different feasible reference or component subset.

Pointwise intervals: percentile or pairs BCa. The latter uses delete-one
jackknife fits and flags undefined acceleration or inadequate tail
resolution. For each estimand family separately, the simultaneous band
uses the empirical 1-alpha quantile (R quantile type 1) of max_j
abs((theta\*\_bj - theta_hat_j)/s\*\_j), with s\*\_j the SD across
successful draws. This is standardized bootstrap, not replicate-wise
studentized max-t. Exact zero basis contrasts are treated as
deterministic. If a nonstructural SD is zero/nonfinite, the band is
withheld for that family. If success fraction is below min_success
(default .90), all inference is withheld while diagnostics remain. Fewer
than two successful refits triggers the existing bootstrap error.

No continuous-domain coverage, new-observation prediction intervals,
post-selection inference, or mixed/cluster/GLM bootstrap is claimed.
Model, reference and process settings are fixed. Pairs resampling is
only justified for exchangeable independent observations; residual and
Gaussian parametric approaches are intended for fixed design under their
respective assumptions. PSOCK support is inherited and awaits runtime
verification. For publication, use 2000 or more successful draws and
assess sensitivity to B and the grid. The implementation limits
attempted draws times total grid rows to 10 million for memory control.

## Artifacts

- R/trace-bootstrap.R and man/mix_trace_bootstrap.Rd: public interface
  and methods.
- R/plotting.R: unified ggplot2 adapter, pointwise/simultaneous and
  mean/effect choices, shared table.
- tests/testthat/test-trace-bootstrap-06B.R: regression tests (NOT_RUN).
- inst/examples/trace-bootstrap-mixtures.R: simulated substrate, flour
  and coating cases.
- vignettes/v14-trace-bootstrap.Rmd: usage and assumptions (not
  rendered).
- tools/trace_bootstrap_benchmark.py and
  inst/metadata/trace_bootstrap_benchmark_06B.json: independent
  calculations, 33 checks, 4000 parametric draws.

## Evidence

All 33 independent numerical checks passed, including feasibility, joint
draw algebra, fixed reference, constant offset, empirical calibration
and a symmetric BCa reference. Empirical 95% calibration on the
bootstrap draws is not an estimate of repeated-sample confidence
coverage. Three existing static checks passed (structure, calls, Rd
signatures). R/Rscript unavailable; testthat, plots, vignette, PSOCK, R
CMD check, coverage simulations and cross-package comparison remain
pending. SCIENTIFIC_PACKAGE_BUILDER not directly executed; the
cumulative development protocol is used. No publication or release
promotion performed.
