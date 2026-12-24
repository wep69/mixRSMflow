# Simulated pedagogical cases, not experimental evidence or formulation advice.
library(mixRSMflow)
if (requireNamespace("lme4",quietly=TRUE)) {
  cases <- list(agronomy=c("coco","compost","sand"), food=c("wheat","rice","oat"), industrial=c("resin","pigment","filler"))
  for (nm in names(cases)) {
    components <- cases[[nm]]; sp <- mix_spec(components)
    # Factor setting represents irrigation, baking or curing conditions, respectively.
    d <- mix_split_plot_design(sp,list(setting=c(-1,1)),"setting",blocks=12,whole_plot_reps=2,base_type="simplex_lattice",degree=2,seed=41)$data
    set.seed(97)
    b <- rnorm(max(d$.block),sd=1); w <- rnorm(max(d$.whole_plot),sd=.7)
    x <- as.matrix(d[,components]); d$y <- drop(x %*% c(9,12,10))+2*x[,1]*x[,2]+.5*d$setting+b[d$.block]+w[d$.whole_plot]+rnorm(nrow(d),sd=.3)
    f <- mix_fit_mixed("y",d,sp,random="(1|.block)+(1|.whole_plot)",process="setting",process_order=1)
    cand <- mix_design(sp,"simplex_lattice",degree=5)$data; cand$setting <- 0
    p <- mix_mixed_bootstrap(f,B=100,method="parametric",newdata=cand[1:3,],candidates=cand,seed=52)
    c <- mix_mixed_bootstrap(f,B=100,method="cluster",groups=c(".block",".whole_plot"),candidates=cand,goal="cost",costs=setNames(c(1,2,3),components),response_bounds=c(10,Inf),seed=53)
    print(nm); print(p$intervals); print(table(c$status$status))
  }
}
