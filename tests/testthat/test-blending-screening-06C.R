# Deterministic repeated observations with exactly cancelling errors per blend.
.mix06c_fit <- function(model="scheffe_special_cubic") {
  sp<-mix_spec(c("A","B","C")); d<-mix_design(sp,"simplex_lattice",degree=3)$data
  d<-d[rep(seq_len(nrow(d)),each=2),]; d$y<-with(d,2*A+3*B+5*C+8*A*B-4*A*C+2*B*C+27*A*B*C)+rep(c(-.2,.2),nrow(d)/2)
  mix_fit("y",d,sp,model=model)
}
test_that("binary and ternary departures isolate canonical blending effects", {
  f<-.mix06c_fit(); a<-mix_blending_effects(f,B=100,seed=5); t<-a$table
  expect_equal(t$estimate,c(2,-1,.5,1+6/9,1),tolerance=1e-9)
  expect_equal(t$se,sqrt(rowSums((a$contrast%*%f$vcov)*a$contrast)),tolerance=1e-10)
  expect_equal(t$p_adjusted,p.adjust(t$p_value,"holm")); expect_equal(a$bootstrap$successful,100L)
  expect_equal(t$boot_lower,apply(a$bootstrap$draws%*%t(a$contrast),2,quantile,.025),ignore_attr=TRUE)
  b<-mix_blending_effects(f,goal="minimize")$table
  expect_equal(b$estimate,t$estimate)
  expect_true(all(b$interpretation[t$interpretation=="synergistic"]=="antagonistic"))
})
test_that("restricted contrasts require feasible anchors and support offsets", {
  sp<-mix_spec(c("A","B","C"),lower=rep(.1,3)); d<-mix_design(sp,"simplex_lattice",degree=3)$data
  d<-d[rep(seq_len(nrow(d)),each=2),]; d$off<-seq_len(nrow(d))/10
  d$y<-with(d,A+2*B+3*C+4*A*B+off)+rep(c(-.1,.1),nrow(d)/2)
  f<-mix_fit("y",d,sp,offset="off")
  expect_error(mix_blending_effects(f),"feasible")
  a<-rbind(a=c(A=.8,B=.1,C=.1),b=c(A=.1,B=.8,C=.1),c=c(A=.1,B=.1,C=.8))
  t<-mix_blending_effects(f,anchors=a)$table
  expect_equal(t$estimate[c(1,5)],c(.49,0),tolerance=1e-9)
  expect_error(mix_screen(f),"offset_value")
  expect_true(all(is.finite(mix_screen(f,offset_value=1)$p_adjusted)))
})
test_that("Cornell linear screening and aggregation use independent contrasts", {
  sp<-mix_spec(c("A","B","C")); d<-mix_design(sp,"simplex_lattice",degree=2)$data
  d<-d[rep(seq_len(nrow(d)),each=2),]; d$y<-with(d,2*A+2*B+5*C)+rep(c(-.1,.1),nrow(d)/2)
  f<-mix_fit("y",d,sp,model="scheffe_linear")
  z<-mix_component_importance(f,n=101,equivalence_margin=.2)
  expect_equal(z$table$slope,c(-1.5,-1.5,3),tolerance=1e-8)
  expect_equal(z$joint_test$df1,2); expect_equal(sum(z$table$relative_importance),1)
  expect_equal(z$table$rank[3],1); expect_equal(z$table$rms[1],z$table$rms[2],tolerance=1e-9)
  expect_equal(mix_component_merge_test(f,c("A","B"))$test$p_value,1,tolerance=1e-10)
  expect_equal(mix_blending_effects(f)$table$status,rep("structural_zero",5))
  a<-mix_screen(f,reference=c(C=.2,B=.3,A=.5)); b<-mix_screen(f,reference=c(A=.5,B=.3,C=.2))
  expect_equal(a,b)
})
test_that("quadratic aggregation imposes equality of all relevant interactions", {
  sp<-mix_spec(c("A","B","C")); d<-mix_design(sp,"simplex_lattice",degree=3)$data
  d<-d[rep(seq_len(nrow(d)),each=2),]; d$y<-with(d,2*(A+B)+3*C+4*(A+B)*C)+rep(c(-.1,.1),nrow(d)/2)
  f<-mix_fit("y",d,sp); z<-mix_component_merge_test(f,c("A","B"))
  expect_equal(z$test$df1,3); expect_equal(z$test$p_value,1,tolerance=1e-9)
  expect_equal(drop(z$contrast%*%z$coefficients),rep(0,3),tolerance=1e-10,ignore_attr=TRUE)
  expect_error(mix_component_merge_test(.mix06c_fit(),c("A","B")),"full Scheffe")
})
