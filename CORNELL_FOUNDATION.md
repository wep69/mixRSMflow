# Cornell foundation and validation ledger

Source: John A. Cornell (2002), Experiments with Mixtures, 3rd ed.,
Wiley, ISBN 0-471-39367-3. User-provided PDF has 674 pages. Printed page
1 is PDF page 20. The book is not bundled with this source snapshot. The
contents and preface were inspected, and sections 1.1, 1.3, 2.1–2.8,
2.15 and 4.1–4.2 were consulted selectively; this is not a claim of full
chapter-by-chapter reading. The section-level mapping is in
inst/metadata/cornell_traceability.csv. Mapped functions are
implementation targets or existing candidates, not proof of equivalence.

## Benchmark C02-01

The numerical reference is Cornell Table 2.4 (p. 38), equation 2.24
(p. 39), Table 2.7 and its rounding note (p. 45), Table 2.8 (p. 46), and
the prediction example (p. 40). Independent least squares with NumPy and
SciPy reproduces the six coefficients and exact sums of squares. The
book reports F=35.1 after intermediate rounding; using the raw
observations gives 35.20317073170729. The printed approximate confidence
interval at (2/3,1/3,0) is (14.2,16.2); full-precision computation gives
(14.10794,16.20317). Do not tune code to rounded published values.
Lack-of-fit has zero df because six distinct compositions estimate six
parameters. PRESS here leaves out individual observations, not entire
compositions.

## Changes

- mix_compare() includes R2_adjusted using residual and total degrees of
  freedom, with NA when undefined. The centered null model is used when
  the constant lies in the fitted column space; known offsets are
  removed before computing total sums of squares.
- tests/testthat/test-cornell-ch02.R contains tests for fit, covariance,
  ANOVA, prediction, leverage, PRESS, equivalent slack
  reparameterization, lattice/centroid counts and basis ranks, and the
  lower-bound transformation of section 4.2.
- tools/cornell_benchmark.py was executed independently; output in
  inst/metadata/cornell_benchmark.json. R package tests were not run;
  R/Rscript is unavailable.

## Next priorities

02A: Audit geometry and strict input validation. Current lattice design
filters a global lattice under constraints instead of constructing a
lattice in the pseudocomponent simplex. The extreme-vertex design
computes midpoints for all vertex pairs, including diagonals;
distinguish true edges using common active constraints and affine rank.
Verify symmetric-simplex design against section 4.12, rather than
assuming a plus/minus coordinate design is equivalent. Audit fixed
components and regions of reduced dimension. 02B: implement verified
face/edge construction and chapter 4 reference cases. 02C: audit
independent coordinates, ellipsoids and rotatability. Later:
checkpoints, model reduction, Cox/Piepel directions, alternative models,
split plot, mixture amount, blocking, multivariate biplots, and
remaining benchmarks.

Bootstrap BCa, Pareto, probability of specification compliance,
interactive isosurfaces and publication exports are planned modern
extensions, not claimed as direct implementations of Cornell’s text.
Compatibility with rsmFlow remains to be verified against its source.
SCIENTIFIC_PACKAGE_BUILDER is not directly available in the accessible
skill catalog; the prior project workflow is applied as a manual
protocol.
