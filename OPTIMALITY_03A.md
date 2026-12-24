# 03A \| Information criteria and independent integration

Base: 0.3.0.9003. Version: 0.4.0.9001. Classical independent,
homoscedastic linear model only. No certification in R.

- M = X’X/n. D = det(M)^(1/p), A = tr(M^-1), I = mean(f’M^-1 f), G =
  max(f’M^-1 f), E = lambda_min(M). Maximize D/E; minimize A/I/G.
  G-efficiency = p/G (finite support includes design rows). A and E
  depend on the chosen basis/units. Relative efficiencies are ratios to
  a reference, on identical I/G support, and can exceed one when the
  reference is worse.
- `measures` now consistently uses normalized information.
  `unscaled_measures` uses X’X; `prediction_variance` and original FDS
  column remain relative to sigma^2, `scaled_prediction_variance`
  multiplies by n. This is an intentional numerical API change for
  A/I/G; update downstream calculations accordingly.
- Default I and FDS use 1,000 independent accepted Dirichlet(1,…,1)
  draws without projection. Explicit evaluation means an equally
  weighted discrete target measure, not a claim of uniformity. Default G
  uses feasible finite candidate support in search; evaluation
  additionally includes observed design rows, and the reference design
  rows when comparing. No continuous maximum certificate. Rejection is
  bounded and fails explicitly for narrow or lower-dimensional regions;
  user-supplied integration is required. Process levels are weighted
  equally over the observed/supplied discrete combinations; MC SE is
  reported only for the pure-mixture default.
- SVD provides full-rank inverse, determinant and design condition
  number; information condition number is its square. Numerical
  tolerance is relative to the largest singular value, and sensitive to
  basis scaling. Classical singular designs are rejected. Bayesian prior
  precision must be symmetric positive semidefinite, and posterior
  precision must admit Cholesky. Search remains heuristic; robust
  aggregation, initialization, exchange convergence and exact moments
  are future work. Other legacy uses of generalized inverse (e.g. IMSE)
  are not audited here.
- Independent benchmark derives E\[x_i x_j\]=(1+delta_ij)/(q(q+1)) for
  uniform simplex. Balanced pure-component linear design has I=2q/(q+1)
  and G=p=q; relative criteria invariant to exact replication. Python
  checks validate formulas, not R execution. R tests written; R/Rscript
  unavailable. Existing project workflow followed without direct
  SCIENTIFIC_PACKAGE_BUILDER execution.

References: Cornell (2002), chapter 8 section 8.6 and chapter 5 appendix
5A (topic mapping); NIST Engineering Statistics Handbook, D-optimal
designs,
<https://www.itl.nist.gov/div898/handbook/pri/section5/pri521.htm> ;
I-optimal or G-optimal: Do we have to choose?,
<https://doi.org/10.1080/08982112.2023.2194963> .
