# Construct replicated whole plots in complete blocks

Construct a complete crossed design with independent whole-plot units
and hierarchical randomization.

## Usage

``` r
mix_split_plot_design(spec, process, hard_to_change, blocks=2L, whole_plot_reps=1L,
base_type="simplex_centroid", degree=2L, randomize=TRUE, seed=1L)
```

## Arguments

- spec:

  Mixture specification.

- process:

  Named numeric process levels.

- hard_to_change:

  Hard-to-change process variable names.

- blocks:

  Number of complete independent blocks.

- whole_plot_reps:

  Independent whole plots per hard-setting within block.

- base_type:

  Base mixture design.

- degree:

  Lattice degree.

- randomize:

  Randomize whole plots and subplots at their proper levels.

- seed:

  Random seed.

## Value

A mix_design object.

## Examples

``` r
sp <- mix_spec(c("A", "B", "C"))
d <- mix_split_plot_design(sp, list(temp = c(20, 40)), "temp",
  blocks = 3, whole_plot_reps = 2, seed = 2)
head(d$data)
#>           A         B         C .run temp .whole_plot .subplot .block
#> 1 1.0000000 0.0000000 0.0000000    1   20           1        1      1
#> 2 0.5000000 0.0000000 0.5000000    2   20           1        2      1
#> 3 0.3333333 0.3333333 0.3333333    3   20           1        3      1
#> 4 0.5000000 0.5000000 0.0000000    4   20           1        4      1
#> 5 0.0000000 0.5000000 0.5000000    5   20           1        5      1
#> 6 0.0000000 0.0000000 1.0000000    6   20           1        6      1
```
