.binary_process_fixture <- function(total=1) {
  sp <- mix_spec(c("A","B"),total=total,lower=c(.1,.3)*total,upper=c(.7,.9)*total)
  d <- expand.grid(x=seq(.1,.7,length.out=7),temperature=c(1,2,3),rep=1:2)
  d$A <- d$x*total; d$B <- (1-d$x)*total
  d$y <- 2+8*d$x-6*d$x^2+.5*d$temperature+2*d$x*d$temperature+ifelse(d$rep==1,-.1,.1)
  d$quality <- 4-2*d$x+.2*d$temperature+ifelse(d$rep==1,-.05,.05)
  f <- mix_fit("y",d,sp,"scheffe_quadratic",process="temperature",process_order=1,mixture_process=TRUE)
  list(sp=sp,d=d,f=f)
}
test_that("binary process grid uses original composition units and covariance", {
  f <- .binary_process_fixture(); a <- mix_binary_process_data(f$f,resolution=13,process_resolution=5,quantity="mean_se")
  expect_equal(nrow(a$grid),65L); expect_equal(rowSums(a$newdata[c("A","B")]),rep(1,65),tolerance=1e-10)
  expect_equal(range(a$grid$.x),c(.1,.7)); expect_equal(range(a$grid$.z),c(1,3))
  nd <- data.frame(x=a$grid$.x,temperature=a$grid$.z)
  m <- lm(y~(x+I(x^2))*temperature,data=f$d)
  pr <- predict(m,nd,se.fit=TRUE)
  expect_equal(a$grid$.prediction,unname(pr$fit),tolerance=1e-8)
  expect_equal(a$grid$.se,unname(pr$se.fit),tolerance=1e-8)
  b <- mix_binary_process_data(.binary_process_fixture(100)$f,resolution=13,process_resolution=5,quantity="prediction_variance")
  expect_equal(b$grid$.value,a$grid$.se^2,tolerance=1e-8); expect_equal(b$grid$.x,100*a$grid$.x,tolerance=1e-8)
  expect_error(mix_binary_process_data(f$f,process_range=c(0,3)),"within")
  expect_error(mix_binary_process_data(f$f,process_levels=c(2,1)),"increase")
  expect_error(mix_binary_process_data(f$f,process_values=c(temperature=2)),"every other")
  expect_error(mix_binary_process_data(f$f,process="unknown"),"Select")
})
test_that("fixed secondary settings and offsets are respected", {
  f <- .binary_process_fixture(); d <- f$d[rep(seq_len(nrow(f$d)),2),]; d$pressure <- rep(c(4,5),each=nrow(f$d)); d$off <- .2*d$pressure
  d$y <- d$y + d$pressure + d$off
  g <- mix_fit("y",d,f$sp,"scheffe_linear",process=c("temperature","pressure"),process_order=1,offset="off")
  a <- mix_binary_process_data(g,process="temperature",process_values=c(pressure=4),offset_value=.8,resolution=7,process_resolution=3)
  expect_true(all(a$newdata$pressure==4)); expect_equal(nrow(a$observed),nrow(f$d))
  expect_error(mix_binary_process_data(g,process="temperature",offset_value=.8,process_values=c(pressure=6)),"outside")
  expect_error(mix_binary_process_data(g,process="temperature"),"offset_value")
})
test_that("amount and multiresponse maps update budget and preserve criteria", {
  f <- .binary_process_fixture(); d <- f$d
  m <- mix_fit_amount("y",d,f$sp,amount="temperature",order=1)
  g <- mix_fit_amount("quality",d,f$sp,amount="temperature",order=1)
  opt <- mix_multiopt(list(y=m,quality=g),c(y="maximize",quality="minimize"),list(y=list(low=2,high=10),quality=list(low=2,high=5)),constraints=list(y=c(min=4)),costs=c(A=3,B=1),budget=5,process_values=c(temperature=2),resolution=12,random_candidates=0)
  a <- mix_binary_process_data(opt,quantity="overlay",resolution=13,process_resolution=5)
  expect_equal(a$grid$.cost,(1+2*a$grid$.x)*a$grid$.z,tolerance=1e-8)
  expect_equal(a$grid$.feasible,a$predictions[,"y"]>=4-opt$response_tol & a$grid$.cost<=5+opt$opt_tol)
  expect_equal(a$grid$.desirability,sqrt(a$desirabilities[,"y"]*a$desirabilities[,"quality"]),tolerance=1e-8)
  for(tp in c("binary_process_overlay","binary_process_desirability")) expect_no_error(ggplot2::ggplot_build(mix_plot(opt,tp,resolution=11)))
  tf <- tempfile(fileext=".pdf"); on.exit(unlink(tf),add=TRUE)
  expect_no_error(mix_plot(m,"binary_amount_surface",engine="base",resolution=11,views=1,file=tf)); expect_gt(file.info(tf)$size,0)
})
test_that("static and interactive plot routes are constructible", {
  f <- .binary_process_fixture()$f
  for(tp in c("binary_process_contour","binary_process_profiles","binary_process_uncertainty")) expect_no_error(ggplot2::ggplot_build(mix_plot(f,tp,resolution=11,language="pt")))
  for(tp in c("binary_process_surface","binary_process_wireframe")) {
    tf <- tempfile(fileext=".pdf"); on.exit(unlink(tf),add=TRUE)
    expect_no_error(mix_plot(f,tp,resolution=11,views=1,file=tf)); expect_gt(file.info(tf)$size,0)
    if(requireNamespace("plotly",quietly=TRUE)) expect_s3_class(mix_plot(f,tp,engine="plotly",resolution=7),"plotly")
  }
  if(requireNamespace("shiny",quietly=TRUE)) expect_s3_class(run_mixrsm_app(demo=FALSE,launch=FALSE),"shiny.appobj")
})
