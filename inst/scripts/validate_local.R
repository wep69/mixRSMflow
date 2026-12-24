#!/usr/bin/env Rscript
# 12C: run only on an isolated source copy, with evidence outside the copy.
main <- function() {
  a <- commandArgs(trailingOnly = TRUE)
  if (length(a) != 5L) stop('Usage: validate_local.R <work-source> <evidence> <library> <core|full> <yes|no>')
  pkg <- normalizePath(a[1], winslash='/', mustWork=TRUE)
  ev <- normalizePath(a[2], winslash='/', mustWork=TRUE)
  lib <- normalizePath(a[3], winslash='/', mustWork=TRUE)
  profile <- match.arg(a[4], c('core','full')); install <- identical(a[5], 'yes')
  if (pkg == ev || startsWith(ev,paste0(pkg,'/')) || pkg == lib || startsWith(lib,paste0(pkg,'/'))) stop('Evidence and library must be outside source.')
  .libPaths(c(lib,.libPaths()))
  Sys.setenv(R_LIBS_USER=paste(.libPaths(),collapse=.Platform$path.sep), MIXRSMFLOW_TEST_PSOCK=if(profile=='full') 'true' else 'false', MIXRSMFLOW_TEST_STAN=if(profile=='full') 'true' else 'false')
  options(repos=c(CRAN='https://cloud.r-project.org'), warn=1)
  d <- read.dcf(file.path(pkg,'DESCRIPTION'))[1,]; ver <- unname(d['Version'])
  stages <- c('environment','dependencies','parse','roxygen','build','install','api','testthat','battery','examples','vignettes','external','graphics_export','check')
  res <- data.frame(stage=stages,status='NOT_RUN',detail='',seconds=NA_real_,stringsAsFactors=FALSE)
  flush <- function() utils::write.csv(res,file.path(ev,'stage_results.csv'),row.names=FALSE,na='')
  flush()
  run <- function(id, expr) {
    i <- match(id,res$stage); start <- proc.time()[3]; log <- file.path(ev,paste0(id,'.log'))
    con <- file(log,'wt',encoding='UTF-8'); sink(con); sink(con,type='message')
    warnings <- character()
    ans <- tryCatch(withCallingHandlers(force(expr),warning=function(w) { warnings <<- c(warnings,conditionMessage(w)) }),error=function(e) list(status='FAIL',detail=conditionMessage(e)))
    sink(type='message'); sink(); close(con)
    if (is.null(ans)) ans <- list(status='PASS',detail='Completed')
    if (length(warnings)) { writeLines(warnings,file.path(ev,paste0(id,'_warnings.txt'))); if (ans$status=='PASS') ans <- list(status='REVIEW',detail=paste(ans$detail,'Warnings recorded; inspect log.')) }
    res$status[i] <<- ans$status; res$detail[i] <<- ans$detail; res$seconds[i] <<- unname(proc.time()[3]-start); flush(); cat(id,ans$status,ans$detail,'\n')
    invisible(ans$status %in% c('PASS','REVIEW'))
  }
  block <- function(ids,reason) { i <- match(ids,res$stage); res$status[i] <<- 'BLOCKED'; res$detail[i] <<- reason; flush() }
  pass <- function(detail='Completed') list(status='PASS',detail=detail)
  review <- function(detail) list(status='REVIEW',detail=detail)
  fail <- function(detail) list(status='FAIL',detail=detail)
  rbin <- file.path(R.home('bin'),if(.Platform$OS.type=='windows') 'R.exe' else 'R')
  rscript <- file.path(R.home('bin'),if(.Platform$OS.type=='windows') 'Rscript.exe' else 'Rscript')
  child <- function(bin,args,tag,wd=ev) {
    old <- setwd(wd); on.exit(setwd(old),add=TRUE)
    status <- system2(bin,shQuote(args),stdout=file.path(ev,paste0(tag,'_stdout.log')),stderr=file.path(ev,paste0(tag,'_stderr.log')))
    if (!identical(as.integer(status),0L)) stop(tag,' exited ',status)
    invisible(status)
  }
  desc_pkgs <- function(field) { if (!field %in% names(d)) return(character()); trimws(sub('\\s*\\(.*','',strsplit(d[[field]],',',fixed=TRUE)[[1]])) }
  tool <- c('roxygen2','testthat','rcmdcheck','pkgload','knitr','rmarkdown','pkgbuild')
  required <- unique(c(tool,setdiff(c(desc_pkgs('Depends'),desc_pkgs('Imports')),'R'),if(profile=='full') desc_pkgs('Suggests')))
  if (!run('environment',{
    writeLines(c(capture.output(sessionInfo()),paste('R executable:',rbin),paste('Profile:',profile),paste('Source version:',ver),paste('Pandoc:',Sys.which('pandoc')),paste('Quarto:',Sys.which('quarto')),paste('make:',Sys.which('make')),paste('pdflatex:',Sys.which('pdflatex'))),file.path(ev,'session_initial.txt'))
    if (getRversion() < '4.2.0') stop('R >= 4.2.0 required.')
    pass('R version checked; toolchain diagnostics recorded in dependencies.')
  })) { block(stages[-1],'Environment failure'); return(2L) }
  if (!run('dependencies',{
    missing <- required[!vapply(required,requireNamespace,logical(1),quietly=TRUE)]
    if (length(missing) && install) utils::install.packages(missing,lib=lib,dependencies=NA)
    available <- vapply(required,requireNamespace,logical(1),quietly=TRUE)
    versions <- vapply(required,function(p) if(requireNamespace(p,quietly=TRUE)) as.character(utils::packageVersion(p)) else NA_character_,character(1))
    utils::write.csv(data.frame(package=required,available=available,version=versions),file.path(ev,'dependency_status.csv'),row.names=FALSE)
    if (any(!available)) stop('Missing packages: ',paste(required[!available],collapse=', '))
    if (!rmarkdown::pandoc_available()) stop('Pandoc unavailable (RStudio/Quarto installation or PATH).')
    tools_ok <- pkgbuild::has_build_tools(debug=TRUE)
    if(profile=='full' && !tools_ok) stop('R build toolchain not available; install matching Rtools on Windows.')
    if (utils::packageVersion('ggplot2') < '3.4.0' || utils::packageVersion('testthat') < '3.0.0') stop('Dependency version too old.')
    pass('Required profile dependencies detected.')
  })) { block(stages[3:length(stages)],'Dependency failure'); return(2L) }
  if (!run('parse',{
    files <- c(list.files(file.path(pkg,'R'),pattern='\\.[Rr]$',full.names=TRUE),list.files(file.path(pkg,'tests'),pattern='\\.[Rr]$',recursive=TRUE,full.names=TRUE),list.files(file.path(pkg,'inst','examples'),pattern='\\.[Rr]$',full.names=TRUE))
    for(f in files) parse(f,keep.source=TRUE)
    pass(paste(length(files),'R files parsed.'))
  })) { block(stages[4:length(stages)],'Parse failure'); return(2L) }
  doc_hash <- function() { f <- c(file.path(pkg,'NAMESPACE'),list.files(file.path(pkg,'man'),full.names=TRUE),file.path(pkg,'DESCRIPTION')); x <- tools::md5sum(f); names(x) <- substring(names(x),nchar(pkg)+2L); x }
  if (!run('roxygen',{
    before <- doc_hash(); dir.create(file.path(ev,'roxygen_before')); file.copy(file.path(pkg,'NAMESPACE'),file.path(ev,'roxygen_before')); file.copy(file.path(pkg,'DESCRIPTION'),file.path(ev,'roxygen_before')); file.copy(file.path(pkg,'man'),file.path(ev,'roxygen_before'),recursive=TRUE)
    roxygen2::roxygenise(pkg)
    after <- doc_hash(); keys <- union(names(before),names(after)); changed <- keys[is.na(before[keys]) | is.na(after[keys]) | before[keys]!=after[keys]]
    utils::write.csv(data.frame(file=keys,before=unname(before[keys]),after=unname(after[keys])),file.path(ev,'roxygen_hash_diff.csv'),row.names=FALSE)
    if(length(changed)) review(paste(length(changed),'documentation files changed; inspect before and after.')) else pass('No documentation hash differences.')
  })) { block(stages[5:length(stages)],'Roxygen failure'); return(2L) }
  tar <- file.path(ev,paste0('mixRSMflow_',ver,'.tar.gz'))
  if (!run('build',{
    child(rbin,c('CMD','build',pkg),'build_cmd')
    if (!file.exists(tar) || file.info(tar)$size<=0) stop('Expected source tarball missing.')
    pass(basename(tar))
  })) { block(stages[6:length(stages)],'Build failure'); return(2L) }
  if (!run('install',{
    child(rbin,c('CMD','INSTALL','--no-multiarch',paste0('--library=',lib),tar),'install_cmd')
    actual <- normalizePath(find.package('mixRSMflow',lib.loc=lib),winslash='/')
    if (!startsWith(actual,paste0(lib,'/'))) stop('Unexpected installation location.')
    # roxygen may have loaded a source namespace; check installed version in child processes below.
    pass(actual)
  })) { block(stages[7:length(stages)],'Installation failure'); return(2L) }
  # Every subsequent package execution starts in a clean child R process.
  helper <- file.path(pkg,'validation','local','validate_stage.R')
  for (id in c('api','testthat','battery','examples','vignettes','external','graphics_export')) {
    if(profile=='core' && id %in% c('external','graphics_export')) { block(id,'Full profile required'); next }
    run(id,{
      child(rscript,c('--vanilla',helper,id,pkg,ev,lib,profile,ver),paste0(id,'_child'))
      marker <- file.path(ev,paste0(id,'_result.csv'))
      if(!file.exists(marker)) stop('Stage marker missing.')
      m <- utils::read.csv(marker,stringsAsFactors=FALSE)
      if(nrow(m)!=1L || !m$status %in% c('PASS','REVIEW','FAIL','BLOCKED')) stop('Invalid stage marker.')
      list(status=m$status,detail=m$detail)
    })
  }
  run('check',{
    Sys.setenv('_R_CHECK_FORCE_SUGGESTS_'=if(profile=='full') 'true' else 'false')
    chk <- rcmdcheck::rcmdcheck(tar,args='--as-cran',error_on='never',check_dir=file.path(ev,'check'))
    saveRDS(chk,file.path(ev,'rcmdcheck.rds')); print(chk)
    writeLines(c('ERRORS:',chk$errors,'WARNINGS:',chk$warnings,'NOTES:',chk$notes),file.path(ev,'check_messages.txt'))
    if(length(chk$errors)||length(chk$warnings)) fail('R CMD check errors or warnings.') else if(length(chk$notes)) review('R CMD check NOTEs require explicit review.') else pass('0 ERROR, 0 WARNING, 0 NOTE.')
  })
  writeLines(capture.output(sessionInfo()),file.path(ev,'session_final.txt'))
  if(profile=='full' && all(res$status=='PASS')) 0L else 2L
}
quit(status=main())
