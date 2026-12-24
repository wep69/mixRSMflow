# Run after installing mixRSMflow and optional AlgDesign/skpr locally.
# Compare by a common basis and finite candidate/evaluation support, not by
# package-specific reported D, A or G normalization.
library(mixRSMflow)
sp <- mix_spec(c("A","B","C"))
ca <- mix_design(sp,"simplex_lattice",degree=2)$data[sp$components]
common <- function(x) {
  X <- mix_basis(as.data.frame(x),sp,"scheffe_linear")
  exp(as.numeric(determinant(crossprod(X)/nrow(X),logarithm=TRUE)$modulus)/ncol(X))
}
ref <- mix_optimal_design(sp,"scheffe_linear",runs=4,algorithm="exact",candidates=ca,allow_replicates=FALSE)
results <- data.frame(package="mixRSMflow",version=as.character(packageVersion("mixRSMflow")),D=common(ref$data),status="OK")
run <- function(pkg,expr) {
  if(!requireNamespace(pkg,quietly=TRUE)) return(data.frame(package=pkg,version=NA_character_,D=NA_real_,status="NOT_INSTALLED"))
  tryCatch({d <- force(expr); data.frame(package=pkg,version=as.character(packageVersion(pkg)),D=common(d),status=if(anyDuplicated(d[sp$components])) "REPLICATED_SUPPORT_NOT_COMPARABLE" else "OK")},error=function(e) data.frame(package=pkg,version=as.character(packageVersion(pkg)),D=NA_real_,status=conditionMessage(e)))
}
set.seed(42)
results <- rbind(results,run("AlgDesign",AlgDesign::optFederov(~0+A+B+C,data=ca,nTrials=4,criterion="D")$design),
  run("skpr",skpr::gen_design(candidateset=ca,model=~0+A+B+C,trials=4,optimality="D",repeats=20,progress=FALSE)))
# skpr may allow repetition; record that policy before interpreting comparisons.
print(results); utils::write.csv(results,"external-optimality-comparison.csv",row.names=FALSE)
