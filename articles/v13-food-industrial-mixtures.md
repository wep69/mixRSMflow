# Mixtures in food science and industrial chemistry

The following examples are **simulated**, not experimental findings or
manufacturing recipes. They extend the agronomic workflows with two food
and two industrial chemistry applications. Experimental units must be
prepared independently, and hard-to-change conditions must be randomized
at whole-plot level.

| Case | Response | Method |
|----|----|----|
| Flour blends | Texture (arbitrary units) | Scheffe quadratic; directional effects |
| Cereal and protein blends | Sensory score | Fixed within-category ratios; estimability |
| Coating blend | Viscosity (synthetic units) | Mixture-amount polynomial |
| Polymer blend | Film performance (synthetic units) | Replicated split-plot; random intercepts |

The complete script is installed with the package. To reproduce the four
cases:

``` r

source(system.file("examples", "food-industrial-mixtures.R", package="mixRSMflow"))
```

In the fixed-ratio case, separate effects for the two cereal components
cannot be estimated from the experimental design. Fit a model in
independent category totals and variable protein amounts, rather than
reporting aliased coefficients.

For mixture-amount models, use positive total amounts with sufficient
distinct levels, and consider rescaling units before constructing a
high-degree polynomial. A zero amount is not a composition and requires
a separate scientific model. For mixed models, the intervals returned by
[`mix_predict()`](https://wep69.github.io/mixRSMflow/reference/mix_predict.md)
are approximate fixed-effect Gaussian Wald confidence intervals, not
prediction intervals for new experimental units. For a generalized mixed
model, fixed-effects-only predictions are conditional on random effects
being zero, not marginal population averages.

Cox and Piepel directions follow Cornell (2002), section 5.9. Piepel
uses the L-pseudocomponent system; the implementation expresses the step
in original component units. Partial effects are computed as differences
between fitted predictions and the reference. Total effects compare the
two endpoints of the chosen feasible line, not necessarily global
component extrema. Confidence intervals for contrasts are on the link
scale (response scale for Gaussian identity fits). No simultaneous
confidence coverage is implied.

Reference: Cornell, J. A. (2002). *Experiments with Mixtures*, 3rd ed.,
Wiley. Sections 4.13–4.15, 5.9, 7.4 and 7.9.
