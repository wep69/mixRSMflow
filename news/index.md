# Changelog

## mixRSMflow 0.13.0.9007

- Tested every non-executed code block: there are no `\dontrun` examples
  in the package; the eight knitr `eval=FALSE` chunks (v13, v14, v24,
  v25, v30-v33) and all display blocks of the v01-v11 tutorials (never
  run at build time) were executed sequentially per vignette in isolated
  R sessions. Fixed the documentation drift and illustrations that
  failed: `category_totals` as a matrix in the categorized-component
  examples (v02); design-evaluation plots use `type = "vdg"` (v03, v10);
  `red$selected` instead of `red$fit` (v04); `d0$spec`/`d_I$spec`
  instead of the design object as `spec` (v01, v08); estimable
  designs/models for mixture-process and split-plot examples
  (simplex-lattice degree 3 base, `process_order = 1`, linear models for
  truncated constrained subspaces, shrinkage of simulated demo
  proportions into constrained/positive regions; v01, v04, v05, v06,
  v07, v09); segmented example re-based on a degree-8 lattice so both
  segments have residual degrees of freedom and finite intervals (v01,
  v04);
  [`mix_variance_components()`](https://wep69.github.io/mixRSMflow/reference/mix_variance_components.md)
  for a mixed-fit diagnostic (v05); `proposals <- d1$data` in the
  feasibility exercise (v08); `mix_report(fit, ...)` with a fitted model
  (v11); signature-only summary blocks converted from `r to`text (v01).
  No statistical method or package code changed; the vignettes that
  deliberately hide code (`eval = FALSE` setup) remain as tutorials.

## mixRSMflow 0.13.0.9006

- Replace the ScienceDirect publisher URL for Lai, Liu and Hwang (1994)
  with its DOI (`https://doi.org/10.1016/0377-2217(94)90282-8`) in
  vignette v18, the Pareto method note and the reference-verification
  metadata. The win-builder URL check returned HTTP 403 for the
  publisher URL; the DOI resolves. No methods or numerical results
  changed.

## mixRSMflow 0.13.0.9005

- Second local-validation correction round on the 0.13.0.9004 candidate:
  unnamed scalar `amount` in
  [`mix_multiopt()`](https://wep69.github.io/mixRSMflow/reference/mix_multiopt.md)
  results; test expectations aligned with the
  [`mix_optimal_design()`](https://wep69.github.io/mixRSMflow/reference/mix_optimal_design.md)
  error message and the opt-in Stan smoke test; ASCII `\uXXXX` escapes
  in place of literal non-ASCII characters in R code strings; corrected
  `mix_basis` Rd usage (missing `logcontrast_quadratic` default) and
  wrapped overlong Rd usage lines. No statistical method or numerical
  result changed.

## mixRSMflow 0.13.0.9004

- Local Windows validation fixes found by the full
  `VALIDATE_WINDOWS.ps1` run on the frozen 0.13.0.9003 snapshot: rename
  the joint-bootstrap worker argument that collided with the `X` formal
  of `lapply`/`parLapply` (vignettes v19/v21/v26/v32), and use exact
  matching for the `process` plot option so `process_levels` is no
  longer partially matched (vignettes v27/v33). No statistical method or
  numerical result changed.

## mixRSMflow 0.13.0.9003

- Isolated Windows local validation, staged evidence, optional full
  dependency profile and explicit manual release gates. No R validation
  claimed.

## mixRSMflow 0.13.0.9002 (12B)

- Independent numerical replay, geometry and biplot review, Gaussian
  mean coverage reference and numerical edge-case tests. Stable
  log-contrast computation. R runtime NOT_RUN.

## mixRSMflow 0.13.0.9001 (12A)

- Added cross-module integration tests and static API/test inventory.
  Runtime remains NOT_RUN.

## mixRSMflow 0.12.0.9003 (11C)

- Add offline PDF/HTML quick-reference sheets, workflow diagrams, API
  index and historical benchmark catalogue. R runtime NOT_RUN; no
  statistical code changes.

## mixRSMflow 0.12.0.9002 (11B)

- Fill 24 help-example gaps in Rd and roxygen comments; add direct test
  calls, three applied workflows, and supplemental vignette examples. R
  runtime NOT_RUN.

## mixRSMflow 0.12.0.9001 (11A)

- Synchronize public documentation, citation metadata, dependencies and
  bibliography; add reproducible documentation inventory and open
  validation gates. No statistical implementation changes; R runtime
  NOT_RUN.

## mixRSMflow 0.11.0.9003 (10C)

- Add scientific table export, optional presentation backends, analysis
  bundles and localized reports using mix_table. R runtime NOT_RUN.

## mixRSMflow 0.11.0.9002 (10B)

- Extend mix_table to effects, contrasts, structured coefficients,
  bootstrap diagnostics, decisions, Pareto and conformity. Preserve
  source intervals and candidate identities; R runtime NOT_RUN.

## mixRSMflow 0.11.0.9001 (10A)

- Add mix_table for design, design quality, Gaussian ANOVA, GLM residual
  deviance, coefficient intervals, diagnostics and model comparisons.
  Separate raw data and localized presentation. R runtime NOT_RUN.

## mixRSMflow 0.10.0.9006

- 09F: binary mixture-process and amount grids, contours, surfaces,
  wireframes, profiles, nominal desirability/overlay and mean
  uncertainty. Optional Shiny controls and PDF/Plotly output. Runtime
  validation pending.

## mixRSMflow 0.10.0.9005 (09E)

- Add binary optimization, cost, near-optimum, bootstrap pointwise
  bands, optimum histograms/ECDF, desirability, overlay, finite Pareto,
  conformity and stability plots. Retain specification in bootstrap
  objects. R runtime NOT_RUN.

## mixRSMflow 0.10.0.9004 (09D)

- Add binary response, design, pointwise confidence/prediction,
  link-scale uncertainty, residual, endpoint-departure,
  reference-contrast and model-comparison graphics. Default plots for
  binary polytopes now show the response/design segment. R runtime
  NOT_RUN.

## mixRSMflow 0.10.0.9003 (09C)

- Add Cornell GH component-effect biplot, publication theme and
  palettes, HTML widget and static export, and optional interactive
  conversion. Preserve prediction PCA. R runtime NOT_RUN.

## mixRSMflow 0.10.0.9002 (09B)

- Add explicit triangular and tetrahedral meshes, wireframes,
  marching-tetrahedra isosurfaces and fixed-component slices; preserve
  original prediction coordinates. R runtime NOT_RUN.

## mixRSMflow 0.10.0.9001 (09A)

- Replace masked rectangular contours with feasible polygon
  triangulation and linear isobands; add finite point maps, shared
  ternary frames, fixed process/offset settings and link-scale mean SE.
  R runtime NOT_RUN.

## mixRSMflow 0.9.0.9003 (08C)

- Add joint and marginal mean/future conformity, bootstrap mean SE and
  predictive SD, finite-support near-optimum/Pareto stability and
  empirical chance-constrained selection. R runtime NOT_RUN.

## mixRSMflow 0.9.0.9002.1 (08B-R1)

- Add optional PSOCK mixed bootstrap, per-replicate stages and notes,
  explicit event denominators and Monte Carlo SE. Sequential default
  preserved. R runtime NOT_RUN.

## mixRSMflow 0.9.0.9002 (08B)

- Add Gaussian mixed-model parametric and outer-cluster cases bootstrap,
  nested ID renewal, fixed-effect and covariance intervals,
  finite-support mean reoptimization and explicit
  convergence/feasibility diagnostics. R runtime NOT_RUN.

## mixRSMflow 0.9.0.9001 (08A)

- Add joint independent-row Gaussian bootstrap and finite-support
  multiresponse reoptimization, conditional optimum intervals and
  explicit failure/feasibility accounting. R runtime NOT_RUN.

## mixRSMflow 0.8.0.9003 (07C)

- Add finite-support Pareto compromise, optional cost objective,
  weighted L1 loss, ideal distance, range-normalized TOPSIS, epsilon
  filtering and weight sensitivity. Preserve ties and hard constraints.
  Independent Python references 33/33; R NOT_RUN.

## mixRSMflow 0.8.0.9002 (07B)

- Add asymmetric target desirability, explicit hard-bound overlays,
  budget and cost objectives, fixed process and offset settings,
  optional multi-start chord refinement and diagnostics. Grid remains
  default; raw candidate desirabilities are retained even for infeasible
  candidates, with explicit feasibility flags. R execution pending.

## mixRSMflow 0.8.0.9001 (07A)

- Add feasible continuous multi-start chord search, response bounds,
  fixed process/offset settings and linear ingredient cost minimization.
- Add search diagnostics, finite candidate checks and RNG restoration;
  guard unsupported uncertainty workflows. R runtime pending.

## mixRSMflow 0.7.0.9003 (06C)

- Add feasible-anchor binary and ternary additive departures,
  goal-dependent interpretation and shared-resample uncertainty.
- Add directional RMS importance, joint finite-difference screening,
  optional local equivalence tests and exact linear/quadratic
  aggregation restrictions.
- Preserve raw screening p-values and add multiplicity adjustment; fix
  named reference ordering.
- Add synthetic interdisciplinary examples and tests; R runtime pending.

## mixRSMflow 0.7.0.9002 (06B)

- Add shared-resample Cox/Piepel traces with pointwise percentile or
  pairs BCa intervals and approximate finite-grid simultaneous bands for
  means and reference-relative effects.
- Report refit failures, suppress inference below the minimum success
  fraction, and distinguish structural zero contrasts from unavailable
  standardization.
- Add plot adapter and simulated interdisciplinary examples; runtime
  tests pending.

## mixRSMflow 0.7.0.9001 (05B–06A)

- Added mixture-amount fit wrapper and fixed within-category profiles.
- Added replicated split-plot construction with hierarchical
  randomization, fixed-basis checks for GLS/mixed models and variance
  component extraction.
- Normalized Piepel directions to original proportion units; added
  feasible reference-relative contrasts and endpoint effects.
- Added four simulated food science and industrial chemistry examples
  and a vignette.
- Independent numerical benchmarks and static checks only; R validation
  remains pending.

## mixRSMflow 0.6.0.9001 (development, subphases 04B, 04C, 05A)

- Add complete Becker subset options, restricted Cox coefficients and
  quadratic ratio/logratio bases.
- Add joint Gaussian contrast tests, restricted covariance and plug-in
  IMSE; improve hierarchical reduction and influence diagnostics.
- Add complete square-free factorial process basis and crossed-design
  input checks.
- Independent numerical checks 34/34; R runtime NOT_RUN.

## mixRSMflow 0.5.0.9001 (development, subphases 03B, 03C, 04A)

- Add finite-support full and coordinate exchange, bounded exhaustive
  search, rank-aware starts, GA seeding and search diagnostics.
- Add weighted integration and FDS, uncentered VIF and rank-first
  sequential augmentation.
- Audit canonical model bases; reject ambiguous inputs and
  reduced-to-full reparameterization.
- Independent Python checks 41/41; R runtime and external comparisons
  NOT_RUN.

## mixRSMflow 0.4.0.9001 (development, subphase 03A)

- Normalize design quality measures using X’X/n; preserve raw prediction
  variance and expose scaled variance and unscaled criteria separately.
- Separate independent uniform integration samples from finite G support
  and candidate points. Explicit evaluation is an equal-weight discrete
  measure.
- Reject numerical rank loss instead of silently truncating the
  information inverse; validate Bayesian prior precision.
- Add replication-invariance and analytical simplex moment tests. R
  execution NOT_RUN.

## mixRSMflow 0.3.0.9003 (development, subphase 02C)

- Add affine-hull feasible candidate sampling, explicit check/replicate
  run labels and SVD estimability diagnostics.
- Route internal polytope candidate grids through the new generator
  within vertex-enumeration limits.
- Confirm Cornell 4.64 counts and 4.65 discrepancy through exact
  rational incidence. R execution NOT_RUN.

## mixRSMflow 0.3.0.9002 (development, subphase 02B)

- Add
  [`mix_faces()`](https://wep69.github.io/mixRSMflow/reference/mix_faces.md)
  with vertex-set face enumeration, dimension filters and vertex-average
  centroids.
- Add
  [`mix_symmetric_transform()`](https://wep69.github.io/mixRSMflow/reference/mix_symmetric_transform.md)
  implementing Cornell 4.66–4.70 with explicit infeasibility policies;
  preserve the distinct inscribed-simplex constructor.
- Normalize linear inequalities and eliminate exact duplicate
  directions; handle zero rows. Add optional strict L/U pseudocomponent
  validation and coordinate name checks.
- Independent benchmarks: eight-component example matches;
  seven-component example has unresolved edge/face count discrepancy;
  Table 4.13 row 6 has apparent printed error. R validation NOT_RUN.

## mixRSMflow 0.3.0.9001 (development, subphase 02A)

- Classical designs map to an exact L or U pseudocomponent simplex where
  possible; otherwise metadata identifies filtered candidates.
- Extreme-vertex designs add true edge midpoints, identified by common
  active constraints, rather than all pairwise midpoints.
- Symmetric simplex uses a degree-two lattice on a regular inscribed
  simplex in the affine hull; this is not the Cornell section 4.12
  componentwise mapping.
- Singleton handling, input validation and allocation caps added;
  augmented centroid no longer duplicates compositions through run IDs.
- Independent Python geometry checks: 20 cases passed; R testthat and R
  CMD check NOT_RUN.

## mixRSMflow 0.2.0.9002 (Cornell reference consolidation)

- Add adjusted R2 to
  [`mix_compare()`](https://wep69.github.io/mixRSMflow/reference/mix_compare.md),
  respecting the fitted rank and centered or uncentered total.
- Add Cornell chapter 2 numerical regression tests, design-count and
  rank tests, and chapter 4 lower pseudocomponent tests. Independent
  Python benchmark executed; R tests pending.
- Add a chapter-level traceability matrix and distinguish
  reference-derived methods from planned extensions.

## mixRSMflow 0.2.0.9001 (development snapshot)

- Correct centered ANOVA degrees of freedom for models spanning
  constants; weighted/offset-aware decomposition, R2 and PRESS reporting
  for Gaussian fits.
- Validate mixture sums, weights, offsets, finite process coordinates
  and constraint directions. Preserve offsets in predictions; reject
  unsupported weighted prediction intervals.
- Stabilize mixture-process basis across prediction batches; bound GA
  retries; prevent infeasible desirability solutions and retain selected
  terms in residual optimum refits.
- Add
  [`mix_bootstrap()`](https://wep69.github.io/mixRSMflow/reference/mix_bootstrap.md)
  with residual/parametric/pairs methods, percentile intervals, BCa for
  smooth pairs estimands, per-replicate seeds, PSOCK option and failure
  ledger; bootstrap coefficient and trace graphics.
- Add simulated substrate and fertilizer-dose examples and regression
  tests. Remove false local-runtime certification. R execution remains
  pending.

## mixRSMflow 0.1.0.9000

- Initial development source snapshot.
- Added bounded mixture specification, general linear restrictions, L/U
  pseudocomponents, extreme-vertex enumeration, and
  independent-coordinate regions.
- Added simplex-lattice, simplex-centroid, axial, augmented,
  symmetric-simplex, extreme-vertices, multiple-lattice,
  categorized-component, mixture-process, mixture-amount, split-plot,
  blocked, and Latin-square process design constructors.
- Added Scheffe linear through quartic families plus slack-variable,
  inverse, ratio, Cox, log-contrast, Becker/general-blending,
  additive-blending, and Kronecker bases.
- Added Gaussian/GLM fits and optional GLS, mixed-effects, and Bayesian
  backends.
- Added lack-of-fit/pure-error decomposition, collinearity diagnostics,
  hierarchical model reduction, component screening, Cox/Piepel effects,
  and segmented fits.
- Added D/A/I/G/E/T/Alias/Bayesian optimal-design criteria, model-robust
  aggregation, exchange/GA/hybrid search, FDS, VDG, rotatability
  diagnostics, and sequential augmentation.
- Added constrained optimization, GA search, optimum-location
  uncertainty, near-optimal regions, desirability, response constraints,
  Pareto approximation, biplots, and optional GP Bayesian optimization.
- Added publication-oriented vector 3D mixture surfaces, ternary
  contours, Plotly backends, reporting, a Shiny teaching interface,
  simulated datasets, and a capability registry.

### Local runtime validation fixes

- Single-row ratio, Cox, log-contrast, and inverse bases previously
  failed with a `dimnames` mismatch; they now build the correct column
  shape for any number of rows.
- The mixture-process basis (`mixture_process = TRUE`) generated all
  component-by-process cross terms, which are collinear with the process
  main effects because components sum to one; cross terms now omit
  constant columns and the last component’s main effect so the declared
  model is estimable.
- [`mix_design_eval()`](https://wep69.github.io/mixRSMflow/reference/mix_design_eval.md)
  now returns `prediction_variance` as a numeric vector instead of a
  data frame.
- The mixture-specification centre is now corrected to sum exactly to
  the mixture total;
  [`mix_transform()`](https://wep69.github.io/mixRSMflow/reference/mix_transform.md)/[`mix_inverse_transform()`](https://wep69.github.io/mixRSMflow/reference/mix_inverse_transform.md)
  round trips are exact to machine precision instead of inheriting the
  ~1e-8 bisection tolerance.
- [`mix_augment()`](https://wep69.github.io/mixRSMflow/reference/mix_augment.md)
  no longer fails with an `rbind` column mismatch when the parent design
  carries an auxiliary `.run` column; the same alignment bug in the
  [`mix_bo()`](https://wep69.github.io/mixRSMflow/reference/mix_bo.md)
  sequential-objective path was fixed by padding new rows to the
  observation table’s columns.
  [`mix_augment()`](https://wep69.github.io/mixRSMflow/reference/mix_augment.md)
  also gained a `candidates` argument, and its I/G objectives precompute
  the evaluation-grid basis instead of rebuilding it for every
  candidate.
- [`mix_optimum_ci()`](https://wep69.github.io/mixRSMflow/reference/mix_optimum_ci.md)
  now optimizes on the declared grid instead of adding five thousand
  random candidates per call, samples a 1000-point uncertainty cloud,
  and only warns about few successful replicates when fewer than 20%
  succeed.
- [`mix_fit_bayes()`](https://wep69.github.io/mixRSMflow/reference/mix_fit_bayes.md)
  now defaults to `brms::brmsfamily("gaussian")` instead of the
  unexported `brms::gaussian`, removing the `R CMD check` dependency
  warning.
- The mixture-process vignette now declares `process_order = 1` for its
  two-level process factors: a quadratic process model is rank deficient
  on that crossed design, and the vignette explains why.
- The Shiny interface no longer embeds non-ASCII arrow characters,
  keeping all R code files portable ASCII.
- `inst/scripts/validate_local.R` sets `R_LIBS_USER` through
  [`Sys.setenv()`](https://rdrr.io/r/base/Sys.setenv.html) before
  running the frozen battery: `system2(env = ...)` entries were not
  reliably promoted to child environment variables on Windows, which
  made the battery fail to locate the freshly installed build.
- Vignette files were renamed from `NN-*.Rmd` to `vNN-*.Rmd` because
  `R CMD check` requires vignette file names to start with a letter.
- S3 method help pages now use `\method{generic}{class}` markup in their
  `\usage` sections, and all `...` arguments are documented.
- Every exported function now has at least three usage examples in its
  manual page and at least three executed calls across the vignettes (a
  runtime- verified example index was added to the validation vignette).
- The maintainer placeholder was replaced with the real author and
  contact in `DESCRIPTION`.
