# Scientific tables for mixture analysis results

Extract scientific tables without refitting. Separate unrounded numeric
data from localized character display, with notes and metadata.

## Usage

``` r
mix_table(object, type = "auto", level = .95, digits = 4L, p_digits = 4L,
  language = c("en", "pt"), replicate_by = NULL, criterion = NULL,
  units = NULL, title = NULL, missing = "NA")
# S3 method for class 'mix_table'
print(x, ...)
```

## Arguments

- object:

  A mix_design, mix_design_evaluation, mix_fit, mix_diagnostics, or list
  of comparable mix_fit objects; also structured fits, effect,
  bootstrap, optimization and conformity results.

- type:

  One of auto, design, design_summary, design_quality, anova,
  coefficients, diagnostics, diagnostic_summary, comparison; or effects,
  blending, importance, joint_importance, contrast, trace_bootstrap,
  bootstrap, bootstrap_status, bootstrap_diagnostics,
  bootstrap_selection, variance_components, variance_bootstrap, optimum,
  optimum_summary, optimum_interval, near_optimal, desirability,
  overlay, pareto, compromise, sensitivity, conformity,
  conformity_marginal, risk_selected, stability, residual_covariance.

- level:

  Pointwise coefficient confidence level; existing result intervals
  retain their original level.

- digits:

  Decimal places for display only (0 to 12).

- p_digits:

  Decimal places and reporting threshold for p-values (1 to 12).

- language:

  English or Portuguese display.

- replicate_by:

  Replication columns forwarded to mix_anova.

- criterion:

  Optional ordering criterion forwarded to mix_compare.

- units:

  Named character vector keyed by raw column names. Units label columns
  without converting values.

- title:

  Optional title.

- missing:

  Display token for NA, not NaN or infinity.

- x:

  A mix_table object.

- ...:

  Additional print arguments.

## Details

Gaussian coefficient intervals use pointwise t inference; GLM
coefficients use asymptotic normal Wald inference on the link scale. GLM
ANOVA requests yield residual deviance, not Gaussian sums of squares.
Design-quality measures require a precomputed evaluation so the
evaluation support is not silently changed. Structured fixed effects use
approximate GLS t inference or asymptotic normal Wald inference for
mixed models. Precomputed intervals retain their original level and
method; the level argument does not change them. Untyped lists from
mix_blending_effects, mix_component_importance, mix_linear_hypothesis
and mix_compromise require explicit type. Selection and stability
frequencies have distinct denominators. Candidate tables preserve
original column names. Export is deferred. No automatic significance
lettering or selection is performed.

## Value

A mix_table list with data, display, title, notes, units, type,
language, digits, p_digits and metadata. The print method returns the
object invisibly.

## See also

`mix_anova`, `mix_diagnose`, `mix_compare`, `mix_design_eval`

## Examples

``` r
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
tab <- mix_table(f, "coefficients", language = "pt")
tab$data
#>   term estimate  std_error statistic df      p_value conf_low conf_high
#> 1    A        2 0.07953949 25.144742  7 4.015747e-08 1.811919  2.188081
#> 2    B        4 0.07953949 50.289485  7 3.218846e-10 3.811919  4.188081
#> 3  A:B        3 0.36140316  8.300979  7 7.194747e-05 2.145417  3.854583
tab$display
#>   Termo Estimativa Erro padrão Estatística GL  Valor p IC inferior IC superior
#> 1     A     2,0000      0,0795     25,1447  7 < 0,0001      1,8119      2,1881
#> 2     B     4,0000      0,0795     50,2895  7 < 0,0001      3,8119      4,1881
#> 3   A:B     3,0000      0,3614      8,3010  7 < 0,0001      2,1454      3,8546
```
