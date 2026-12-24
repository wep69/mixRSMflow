# Simulated examples, no files created until export is explicitly requested.
library(mixRSMflow)
applications <- list(agronomy=c("coconut_fiber","compost"),food=c("wheat_flour","rice_flour"),industrial=c("resin","plasticizer"))
results <- lapply(applications,function(components) {
  d <- data.frame(A=rep(seq(0,1,length.out=5),each=3)); d$B <- 1-d$A
  d$y <- 2*d$A+4*d$B+3*d$A*d$B+rep(c(-.1,0,.1),5)
  names(d)[1:2] <- components
  fit <- mix_fit("y",d,mix_spec(components))
  list(fit=fit,tables=list(mix_table(fit,"anova",language="pt"),mix_table(fit,"coefficients",language="pt")),plot=mix_plot(fit,"binary_response"))
})
# mix_export_bundle(results$agronomy$tables,tempdir(),plots=list(results$agronomy$plot),table_format="xlsx")
