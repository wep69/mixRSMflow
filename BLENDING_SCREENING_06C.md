# mixRSMflow 0.7.0.9003: 06C

## Scope and evidence

Cumulative update of 0.7.0.9002. Cornell (2002), third edition,
pp. 25–35 (canonical coefficients and additive departures), pp. 244–248
(screening contrasts, especially equations 5.29–5.34). The supplied book
was selectively inspected. The bootstrap bands, descriptive RMS
importance, goal-oriented labels, multiplicity adjustments and local
TOST are package extensions, not attributed to Cornell.

## Implementation

- `mix_blending_effects`: feasible anchors, binary midpoint and ternary
  centroid departures, additional ternary contrast (subtract 4/9 of each
  binary midpoint departure), Gaussian contrast covariance,
  Holm-adjusted p-values, simultaneous Bonferroni confidence intervals
  and optional shared percentile/max-standardized bootstrap. The
  additional contrast isolates the canonical cubic term only in the
  pure-anchor cubic setting; otherwise it is a general contrast. The
  sign of desirability depends on the scientific goal. Structural zeros
  arise from the model specification, not experimental confirmation.
- `mix_component_importance`: local slope contrasts and a joint F test
  over independent rows of the computed finite-difference contrast
  matrix; actual feasible span, endpoint difference, range, trapezoidal
  RMS and normalized descriptive importance. Optional prespecified slope
  equivalence margin with TOST. Not a global screening guarantee or
  variance decomposition.
- `mix_component_merge_test`: exact algebraic restrictions for full
  linear/quadratic Scheffe models without process variables. Test
  equality of linear terms, zero mutual interaction and equality of
  other interactions. No automatic component deletion or refit. Failure
  to reject is not evidence for equivalence.
- `mix_screen`: backward-compatible optional process and offset
  settings, named reference ordering and adjusted p-values.
  `mix_effects` exposes the local slope contrast.
- Three simulated examples (substrate, flour, coating viscosity),
  vignette v15 and four authored R test cases.

## Validation and limitations

Python reference benchmark: 34/34 checks passed (see
tools/blending_screening_benchmark.py and
inst/metadata/blending_screening_benchmark_06C.json). The book’s simple
fuel example gives departure 2 and quadratic coefficient 8. Other
benchmarks are synthetic and algebraic. R/Rscript unavailable; package
tests, parallelism, example execution, vignette rendering, cross-package
comparisons and R CMD check not run. Static audit is not an R parser.
SCIENTIFIC_PACKAGE_BUILDER unavailable for direct execution; development
protocol followed manually. The example of seven-component screening in
Cornell 5.8 still requires a numeric reproduction. Confidence intervals
are conditional on the fixed fitted model, anchors and independent
Gaussian errors. Simultaneous bootstrap bands cover the finite contrast
family only, approximately. Restricted anchors may be feasible but
poorly supported by observed data. Local equivalence does not imply
global equivalence. No global or automatic variable elimination. RMS
rankings are descriptive and do not quantify ranking uncertainty.
Previous geometry discrepancy and runtime gates remain open.
