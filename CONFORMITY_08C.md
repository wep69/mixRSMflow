# Subphase 08C \| mixRSMflow 0.9.0.9003

## Implementation

[`mix_conformity()`](https://wep69.github.io/mixRSMflow/reference/mix_conformity.md)
reconstructs candidate predictions from joint bootstrap coefficient
draws (08A). All evaluated refits, including those without a feasible
optimum, enter the denominator; failed refits are reported. For future
single-unit response vectors, independent Gaussian noise with the
original plug-in residual covariance is added to each refitted mean. The
same noise vector is used at every candidate within a replicate solely
to reduce Monte Carlo comparison noise, not to imply dependence of
physically distinct future units. Model selection and
covariance-estimation uncertainty are not resampled. Mean frequency is
not a posterior probability. Exact specification limits are distinct
from desirability knots and optimization tolerances.

The candidate-level map contains joint probabilities, Monte Carlo SE,
half-run frequencies, near-optimal membership, optional exact
finite-support Pareto membership (with optional cost), exact first-tie
selection frequency and the original nominal objective. The long-form
marginal table contains response-specific frequencies, bootstrap mean SE
and predictive SD = sqrt(mean SE squared + fitted residual variance).
Chance-constrained selection substitutes the empirical probability
threshold for response-mean restrictions, retains budget and nominal
minimum desirability, and ranks by nominal cost or desirability. It does
not certify the probability or global optimum; no feasible candidate is
a finite-support result. Half-run comparison is descriptive. Extreme
empirical probabilities give zero plug-in MCSE and require additional
assessment. Pareto work is bounded; it is opt-in. Candidate output
column collisions are rejected explicitly.

[`mix_plot()`](https://wep69.github.io/mixRSMflow/reference/mix_plot.md)
offers finite-point ternary maps with common probability scales \[0,1\],
without interpolating outside evaluated support. PDF/SVG/PNG/TIFF use
existing devices. Rendering not executed. Examples in Agronomy, Food
Science and Industrial Chemistry are simulated, not real measurements or
recommendations. The procedure extends Cornell (2002) section 8.13; it
is not a method attributed to that book.

## Independent benchmark

Run `python tools/conformity_benchmark_08C.py` with NumPy and SciPy.
22/22 mathematical reference checks passed, using 200000 simulated
correlated vector pairs, analytic Gaussian orthant and one-sided
probabilities, and explicit finite-support enumeration. See
`inst/metadata/conformity_benchmark_08C.json`. The Gaussian orthant
probability for rho=0.7 is 0.3734083444, simulated future conformity
0.372385; the independence product 0.25 is incorrect. At shifted mean 1
with mean variance 0.25 and additional residual variance 1, analytical
mean/future probabilities are 0.9772498681 and 0.8144533152, simulations
0.976775 and 0.81402. These checks do not execute the R implementation
or establish coverage.

## Local validation

Run the existing local Windows validation script and the new
`test-conformity-08C.R` with testthat in the installed development
version. In particular compare serial/PSOCK joint refits, render
probability and SE plots, run the three synthetic examples and v21,
regenerate roxygen2 documentation, and perform R CMD check. The three
static audit scripts passed; R/Rscript unavailable here, runtime
NOT_RUN. No release or CRAN certification.

## Remaining limits

Independent Gaussian unit-weight joint fits only; common model matrix
required for predictive covariance. Mixed-model predictive conformity, a
standalone one-response interface, resampled covariance parameters,
predictive distributions for batch averages, BCa for optima, continuous
optimization per bootstrap draw and frequentist coverage studies are
pending. The chance threshold is applied to a Monte Carlo point
estimate, not a lower confidence bound. The direct
SCIENTIFIC_PACKAGE_BUILDER skill is not available in this environment;
the cumulative static audit and independent benchmark workflow is used
instead.
