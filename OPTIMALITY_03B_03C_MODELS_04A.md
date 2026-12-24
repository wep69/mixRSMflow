# mixRSMflow 0.5.0.9001: 03B, 03C, 04A

Baseline: 0.4.0.9001 (03A). Source changes are cumulative. R/Rscript
unavailable; no claim of R execution or release readiness.

## 03B (target 0.4.0.9002)

- Retain sampled exchange, GA and hybrid; add full point exchange
  (`fedorov`), discrete pair-transfer/one-process-coordinate exchange
  (`coordinate`), and bounded exhaustive enumeration (`exact`). The
  latter considers combinations with or without replacement, not ordered
  runs. Finite candidate support and numerical rank threshold define its
  certificate. It is not a continuous-region optimum certificate.
- QR-based initial support, finite-fitness checks, bounded random
  restarts; seed the GA with a valid design and preserve elitism.
  Multi-model starts are not guaranteed to find a common full-rank
  support in the bounded budget. The default robust aggregation is raw
  mean or worst model loss, not normalized model-wise efficiency.
- Report trace, iterations, candidate evaluations, termination and
  neighborhood per start. Sampled stopping is not full stationarity. The
  point exchange is a sequential full-neighborhood exchange, not an
  optimized rank-one implementation of the original Fedorov algorithm.
  Coordinate exchange is discrete, not a continuous solver. No parallel
  search implemented.
- `T` retains a residualized alternative-basis energy proxy, not a
  general T-optimality criterion with a specified true alternative
  response; Alias and Bayesian criteria need separate validation.

## 03C (target 0.4.0.9003)

- Add explicit integration weights for I/BayesI and design evaluation;
  weighted FDS and comparable relative efficiency on common support. G
  is still a finite-support maximum and VDG is an unweighted summary of
  support. New VIF is uncentered, conditional on the selected
  parameterization, not conventional centered VIF.
- Rank-first sequential augmentation permits incremental estimability
  before optimizing the requested objective. Guard against dropping
  block/process columns; optimum-focused augmentation requires identical
  full-basis pure-mixture model. It minimizes prediction variance at the
  grid optimum, not the covariance of the optimum location.
- External comparison script for AlgDesign/skpr uses one common
  normalized D definition and records versions/errors; it has not been
  run. References:
  <https://search.r-project.org/CRAN/refmans/AlgDesign/html/Federov.html>
  and
  <https://search.r-project.org/CRAN/refmans/skpr/html/gen_design.html>
  (consulted 2026-12-10). AlgDesign reports A as trace divided by number
  of parameters, unlike this package. skpr contrasts and replication
  policy can differ.

## 04A (target 0.5.0.9001)

- Inspect classical linear, quadratic, special/full cubic and
  special/full quartic terms against Cornell (2002), pp. 25–28, 32–34
  and Eq. 2.63 p. 71 (provided PDF). The special quartic includes
  squared ternary terms in lieu of a separate cubic triple term. The
  full quartic implementation is tested by expected dimension and rank,
  not full textbook coefficient replication. Generalizations beyond
  three components are implementation choices, not claims of direct
  transcription of Eq. 2.63.
- Reject empty data, ambiguous basis labels, nonfinite matrix entries,
  invalid process definitions and noninteger/empty term selections.
  Reduced canonical models cannot silently become full slack models
  through reparameterization. Preserve existing raw units for nonunit
  totals; coefficient interpretation is documented.

## Evidence

`tools/optimal_basis_benchmark.py` independently enumerates
ordered/unordered candidate sets, checks 24 model-dimension/rank cases
(q=2..5), Cornell Eq. 2.13 using synthetic responses, Eq. 2.63 rank and
slack subspace equivalence. 41/41 independent checks passed. These
calculations are not execution of R code.
`inst/metadata/optimal_basis_benchmark_03B_04A.json` contains results.
Two testthat files added; not executed. Three static scripts passed; not
a parser or R CMD check. No claim of exact external equivalence. Prior
Cornell geometry discrepancy remains open. Next: 04B alternative model
parameterizations and domain constraints, including Becker/Cox
definitions from chapter 6.
