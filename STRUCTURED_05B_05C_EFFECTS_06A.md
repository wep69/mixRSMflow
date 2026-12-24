# Subphases 05B, 05C, 06A (0.7.0.9001)

Source: Cornell (2002), 3rd ed., sections 4.13–4.15 (categorized
blends), 5.9 (Cox and Piepel), 7.4 (split plots), 7.9 (mixture-amount),
and chapter 8 (blocking). Selected sections were consulted, not the
entire book. All new examples are synthetic.

- 05B: positive distinct amount levels, mass conservation, crossed
  polynomial wrapper and optional fixed/user-specified category
  profiles. Zero-dose and models involving amounts without a defined
  composition are not supported. Fixed internal ratios can make
  component coefficients nonidentifiable.
- 05C: complete replicated blocks with globally unique whole-plot IDs,
  hierarchical randomization, covariance diagnostics, fixed-basis rank
  validation for GLS and mixed effects. Legacy split-plot blocks now
  require the explicit replicated constructor; ordinary designs
  unchanged. Legacy split-plot design is not a substitute for replicated
  whole plots. Mixed confidence intervals are approximate Gaussian
  fixed-effect Wald intervals; no conditional/new-unit prediction
  intervals or GLMM marginal estimates. Block-adjusted rank is reported
  by the balanced block design routine. Original Cornell split-plot
  benchmark not yet reproduced.
- 06A: Cox and Piepel directions both measured per original component
  unit (changed Piepel step scale, not the line), reference included,
  feasible intervals clipped for curved convex regions, one-sided slopes
  at boundaries, covariance-aware pointwise link-scale contrasts. Total
  effect is the difference across the chosen line, not necessarily
  global component extremes. Fixed offset must be explicit; process
  settings default to medians. Full original numerical examples,
  bootstrap traces, simultaneous bands and extension to mixed effects
  remain pending.

Independent checks: `python tools/structured_effects_benchmark.py`.
These verify reference algebra and design/covariance structure, not R
runtime. `testthat` tests authored. No R/Rscript available; no claim of
package installation, runtime correctness, external comparison or R CMD
check. The named builder skill was not directly available in this
environment; prior project’s methodology followed.
