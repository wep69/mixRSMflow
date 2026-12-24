# Data for binary optimization and uncertainty graphics

Prepare graphical data in original units on a feasible one-dimensional
mixture segment, without refitting or reoptimizing.

## Usage

``` r
mix_binary_decision_data(object,type,component=NULL,resolution=101L,
  spec=NULL,response=NULL,quantity=NULL,include_cost=FALSE)
```

## Arguments

- object:

  A compatible optimization, bootstrap, optimum CI or conformity object.

- type:

  Binary decision plot type as documented in `mix_plot`.

- component:

  Focal component, default first varying component.

- resolution:

  Evaluation points for nominal response and cost curves.

- spec:

  Original mixture specification for legacy bootstrap objects without
  it.

- response:

  Marginal response for conformity, or NULL for joint conformity.

- quantity:

  Conformity or stability column.

- include_cost:

  Include cost in Pareto dominance on original finite feasible support.

## Details

Finite candidate sets are not interpolated. Bootstrap bands are
pointwise. Optimum distributions retain the finite solutions only, and
their denominator is reported. Pareto membership uses all response
objectives and optionally cost, within existing feasible candidates. A
bootstrap mean curve requires constant process settings and offset.
Legacy objects with unknown offset metadata are labeled as such.

## Value

A list containing path geometry, long plotting data, optional marker,
bounds, metadata, plot mode and type.

## See also

`mix_plot`, `mix_binary_data`

## Examples

``` r
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
op <- mix_optimize(f, method = "grid", grid_resolution = 21, random_candidates = 0)
mix_binary_decision_data(op, "binary_optimum")$marker
#>          .x   .value .series
#> 1 0.1666667 4.083333 optimum
```
