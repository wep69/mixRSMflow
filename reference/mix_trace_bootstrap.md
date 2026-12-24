# Shared-resample confidence bands for component traces

Constructs confidence intervals and bands for mean responses and effects
relative to a fixed reference using common bootstrap coefficient draws
for all requested component traces.

## Usage

``` r
mix_trace_bootstrap(object, components = NULL, type = c("cox", "piepel"),
  reference = NULL, n = 101L, process_values = NULL, offset_value = NULL,
  B = 1000L, method = c("residual", "parametric", "pairs"),
  interval = c("percentile", "bca"), level = .95, seed = 1L,
  workers = 1L, min_success = .9)
```

## Arguments

- object:

  Independent Gaussian identity mixture fit.

- components:

  Unique component names; defaults to all.

- type:

  Cox or Piepel directions.

- reference:

  Fixed feasible reference composition.

- n:

  Requested points per trace; the reference is always included.

- process_values:

  Fixed named process settings.

- offset_value:

  Known constant offset, required for offset models.

- B:

  Number of attempted refits; at least 100. Recommend 2000 or more.

- method:

  Residual, parametric or pairs resampling.

- interval:

  Pointwise percentile or BCa; BCa requires pairs.

- level:

  Confidence level.

- seed:

  Integer seed.

- workers:

  Number of PSOCK workers.

- min_success:

  Minimum fraction of successful refits required for inference.

## Details

Simultaneous bands use an approximate bootstrap maximum absolute
standardized deviation with standard deviations estimated from the same
draws. Coverage is defined over the finite supplied grid and all
requested components separately for the mean and effect families, not
jointly over both families. These are not prediction bands or
continuous-domain guarantees. Pointwise BCa intervals may be unavailable
when the delete-one jackknife is singular or tail resolution is
insufficient. Fixed reference contrasts have zero uncertainty. Inference
is conditional on the selected model, reference and process settings.
Correlated observations, mixed models and GLMs are not supported.

## Value

A list of class `mix_trace_bootstrap` containing a long-format table,
trace geometry, shared coefficient draws and refit failure records in
`bootstrap`, critical values, band status and audit metadata.

## Examples

``` r
sp <- mix_spec(c("A","B","C"))
d <- mix_demo_data("mixture", n_rep=3, seed=2)
f <- mix_fit("response",d,sp)
b <- mix_trace_bootstrap(f,n=11,B=100,seed=12)
head(b$table)
#>           A         B         C      .delta .trace_component .trace_point
#> 1 0.0000000 0.5000000 0.5000000 -0.33333333                A            1
#> 2 0.1000000 0.4500000 0.4500000 -0.23333333                A            2
#> 3 0.2000000 0.4000000 0.4000000 -0.13333333                A            3
#> 4 0.3000000 0.3500000 0.3500000 -0.03333333                A            4
#> 5 0.3333333 0.3333333 0.3333333  0.00000000                A            5
#> 6 0.4000000 0.3000000 0.3000000  0.06666667                A            6
#>   .trace_estimand .trace_estimate  .trace_se .trace_lower .trace_upper
#> 1            mean        6.665381 0.10585054     6.468640     6.863567
#> 2            mean        6.495802 0.07819825     6.330858     6.661347
#> 3            mean        6.321921 0.06438423     6.195244     6.452614
#> 4            mean        6.143740 0.06138576     6.024741     6.260969
#> 5            mean        6.083391 0.06165308     5.969406     6.194927
#> 6            mean        5.961258 0.06271480     5.839543     6.069301
#>   .trace_sim_lower .trace_sim_upper .trace_status
#> 1         6.376393         6.954370            ok
#> 2         6.282308         6.709295            ok
#> 3         6.146142         6.497700            ok
#> 4         5.976148         6.311333            ok
#> 5         5.915068         6.251713            ok
#> 6         5.790037         6.132480            ok
```
