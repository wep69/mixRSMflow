# mixRSMflow 0.10.0.9005 \| 09E

Baseline: 0.10.0.9004 (09D). Scope: graphics for binary mixtures and
feasible polytope segments; no changes to estimators or search
algorithms. The update adds one public data accessor and ten plot types.
The graphics registry has four new entries. Existing R runtime remains
unavailable; no build or R CMD check claimed.

## Implementation

- [`mix_binary_decision_data()`](https://wep69.github.io/mixRSMflow/reference/mix_binary_decision_data.md)
  returns original composition path, long plotting data, optimum markers
  and explicit statistical metadata.
- `binary_optimum`, `binary_cost`, `binary_near_optimum`: nominal
  prediction/cost curves at the original fixed process/offset settings,
  with feasibility evaluated at nodes, stored optimum and near-optimum
  points (no certified continuous region). The stored optimum is for its
  original objective, not necessarily the minimum plotted cost or
  maximum plotted response.
- `binary_bootstrap`: pointwise mean intervals from the existing
  ordinary bootstrap object, matched by original row identifiers.
  Distinct composition coordinates, constant process and offset
  required. Legacy objects need original `spec` and are labeled if fixed
  offset is unverified. Connecting the evaluated nodes is graphical
  only. No new bootstrap is run.
- `binary_optimum_density`: histogram or empirical cumulative
  distribution from finite recorded optima (ordinary bootstrap, optimum
  CI, joint or mixed bootstrap); no KDE smoothing or inferred continuous
  density. Boundary count and attempted denominator displayed. This is a
  marginal composition distribution, conditional on finite solutions.
- `binary_desirability`, `binary_overlay`: individual and global
  desirability; response restrictions, budget, minimum desirability and
  joint feasibility. Evaluated support only; no interpolation.
- `binary_pareto`: finite feasible candidates, exact dominance across
  all oriented response objectives, optional minimized cost. This is not
  continuous Pareto optimization. Explicit `type="pareto"` retains the
  legacy plot of the first two responses.
- `binary_conformity`: marginal or joint mean/future probabilities;
  stored risk threshold and selection only for the corresponding joint
  quantity. No new probability estimate is generated.
- `binary_stability`: conformity object frequencies with correct
  denominator (evaluated refits or feasible refits as applicable); or
  joint/mixed bootstrap selection frequencies per attempt or conditional
  on feasible optima. Frequencies are not predictive probabilities.

New bootstrap objects retain the original specification, and ordinary
bootstrap records whether prediction offsets were constant. All
composition support is checked against the original feasible segment,
not merely the focal coordinate. Default plots now route binary optimum,
optimum CI, multiopt and conformity objects to the matching binary
graphics. Existing `pareto` response-space plot remains explicit.
Graphics use ggplot2 and existing static/Plotly export routes; Plotly
may drop the complementary axis. Portuguese/English captions are
included; some series/quantity identifiers remain in English. No Shiny
integration was added in this round. No new dependencies.

## Independent reference checks

Executed `python tools/binary_decision_benchmark_09E.py`: 26/26 PASS.
Reference values: minimum cost at A=0.13962038997, total cost
2.55848155989; quadratic maximum at A=2/3 and response 4.6666666667;
37/61 joint-feasible grid nodes under benchmark conditions; 54 Pareto
candidates under the separate response-minimum constraint; 6 finite
optimum draws out of 8 attempts, 4 boundary atoms. Example mean
conformity 0.9772498681 versus predictive conformity 0.7711929666 under
stated Gaussian reference assumptions. These tests are independent
mathematical references, not execution of the R implementation.

Three existing static verifiers pass; see JSON results. They are not an
R parser or visual tests. Earlier unresolved 09C Cornell coefficient
discrepancy is not resolved here. No scientific skills executed
directly, no parallel agent execution claimed.

## Local validation (Windows 11)

Extract the source archive. From the parent directory in R, run
`install.packages(c("testthat","ggplot2","roxygen2","devtools","rmarkdown","knitr"))`
if necessary, then `devtools::load_all("mixRSMflow")` and
`testthat::test_file("mixRSMflow/tests/testthat/test-binary-decisions-09E.R")`.
Run all package tests (`devtools::test("mixRSMflow")`), then build and
check using `R CMD build mixRSMflow` and
`R CMD check --as-cran mixRSMflow_0.10.0.9005.tar.gz` in a terminal with
R on PATH. Regenerate Rd via roxygen2 as part of the existing release
gate and inspect changes. Render v26 and the simulated examples; verify
actual axis alignment, missing intervals, boundary atoms, membership
legend, and output PDF/SVG/TIFF/HTML. Test Plotly conversion separately
with optional packages installed. Correct any issues before promotion;
this is a development snapshot, not a validated release.

## Next

09F (0.10.0.9006): binary mixture-process/amount surfaces, profiles,
uncertainty and interactive/Shiny integration. Continuous region
certification and simultaneous bootstrap bands in this binary API are
not included in 09E. Phase 10 remains deferred.
