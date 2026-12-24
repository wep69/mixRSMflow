# Regenerate the three README figures (run from the repository root with
# mixRSMflow installed):  Rscript tools/README_figures.R
library(mixRSMflow)

out <- file.path("man", "figures", "readme")
dir.create(out, showWarnings = FALSE, recursive = TRUE)

## Fig. 1: ternary contour (core workflow)
spec <- mix_spec(c("A", "B", "C"))
dat <- mix_demo_data("mixture", n_rep = 3, seed = 20260813)
fit <- mix_fit("response", dat, spec, model = "scheffe_quadratic")
p1 <- mix_plot(fit, type = "ternary_contour", resolution = 25)
mix_export_plot(p1, file.path(out, "fig01_ternary_contour.png"), dpi = 200)

## Fig. 2: binary confidence band
d2 <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 3))
d2$B <- 1 - d2$A
d2$y <- with(d2, 2 * A + 4 * B + 3 * A * B) + rep(c(-.1, 0, .1), 5)
f2 <- mix_fit("y", d2, mix_spec(c("A", "B")), model = "scheffe_quadratic")
p2 <- mix_plot(f2, "binary_confidence", language = "pt")
mix_export_plot(p2, file.path(out, "fig02_binary_confidence.png"), dpi = 200)

## Fig. 3: binary-process profiles
sp3 <- mix_spec(c("A", "B"), lower = c(.1, .3), upper = c(.7, .9))
d3 <- expand.grid(A = seq(.1, .7, length.out = 7), temperature = c(1, 2, 3), rep = 1:2)
d3$B <- 1 - d3$A
d3$y <- 2 + 8 * d3$A - 6 * d3$A^2 + .5 * d3$temperature +
  2 * d3$A * d3$temperature + ifelse(d3$rep == 1, -.1, .1)
f3 <- mix_fit("y", d3, sp3, process = "temperature", process_order = 1,
              mixture_process = TRUE)
p3 <- mix_plot(f3, "binary_process_profiles", process_levels = c(1, 2, 3))
mix_export_plot(p3, file.path(out, "fig03_binary_process_profiles.png"), dpi = 200)

cat("wrote figures to", normalizePath(out), "\n")
