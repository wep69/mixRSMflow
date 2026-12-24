#!/usr/bin/env Rscript
# Executed in a fresh R process against the installed local tarball.
a <- commandArgs(trailingOnly=TRUE)
stopifnot(length(a)==6L)
id <- a[1]; pkg <- a[2]; ev <- a[3]; lib <- a[4]; profile <- a[5]; ver <- a[6]
.libPaths(c(lib,.libPaths()))
library(mixRSMflow,lib.loc=lib)
stopifnot(as.character(packageVersion('mixRSMflow'))==ver,
          startsWith(normalizePath(find.package('mixRSMflow'),winslash='/'),paste0(normalizePath(lib,winslash='/'),'/')))
pass <- function(detail) list(status='PASS',detail=detail)
review <- function(detail) list(status='REVIEW',detail=detail)
fail <- function(detail) list(status='FAIL',detail=detail)
run_stage <- function() {
  if(id=='api') {
    ns <- readLines(file.path(pkg,'NAMESPACE'),warn=FALSE)
    expected <- sub('^export\\((.*)\\)$','\\1',grep('^export\\(',ns,value=TRUE))
    actual <- getNamespaceExports('mixRSMflow'); tab <- data.frame(export=expected,installed=expected %in% actual,callable=vapply(expected,function(x) is.function(getExportedValue('mixRSMflow',x)),logical(1)))
    write.csv(tab,file.path(ev,'installed_api.csv'),row.names=FALSE)
    if(length(expected)!=80L || !setequal(expected,actual) || !all(tab$callable)) return(fail('Installed API does not match 80 expected exports.'))
    return(pass('80 exported functions verified in installed build; not 80 runtime correctness certificates.'))
  }
  if(id=='testthat') {
    result <- testthat::test_dir(file.path(pkg,'tests','testthat'),reporter='summary',load_package='installed',package='mixRSMflow',stop_on_failure=FALSE,stop_on_warning=FALSE)
    saveRDS(result,file.path(ev,'testthat_results.rds')); t <- as.data.frame(result)
    cols <- c('failed','error','warning','skipped'); if(!all(cols %in% names(t))||!nrow(t)) stop('Unrecognized or empty testthat result schema.')
    if('result' %in% names(t)) t$result <- NULL
    write.csv(t,file.path(ev,'testthat_results.csv'),row.names=FALSE)
    if(anyNA(t[cols])) stop('Missing test result statuses.')
    if(nrow(t)<147L || sum(t$failed)+sum(t$error)+sum(t$warning)>0L) return(fail('Test errors, failures, warnings or incomplete test inventory.'))
    if(any(t$skipped)) return(review(paste(sum(t$skipped),'skipped test blocks; not treated as passes.')))
    return(pass(paste(nrow(t),'executed test blocks, no errors/failures/warnings/skips.')))
  }
  if(id=='battery') {
    outfile <- file.path(ev,'validation_battery_results.csv')
    script <- file.path(pkg,'inst','scripts','run_validation_battery.R')
    # Run separately: frozen script can call quit().
    rb <- file.path(R.home('bin'),if(.Platform$OS.type=='windows') 'Rscript.exe' else 'Rscript')
    status <- system2(rb,shQuote(c('--vanilla',script,outfile)))
    if(!identical(as.integer(status),0L) || !file.exists(outfile)) return(fail('Frozen battery failed.'))
    t <- read.csv(outfile); if(nrow(t)!=4L || anyNA(t$pass) || !all(t$pass)) return(fail('Frozen battery incomplete or failed.'))
    return(pass('4 frozen reference checks passed.'))
  }
  if(id=='examples') {
    scripts <- sort(list.files(file.path(pkg,'inst','examples'),pattern='\\.[Rr]$',full.names=TRUE))
    rb <- file.path(R.home('bin'),if(.Platform$OS.type=='windows') 'Rscript.exe' else 'Rscript')
    base <- file.path(ev,'example_runs'); dir.create(base); old <- getwd(); on.exit(setwd(old),add=TRUE)
    status <- vapply(scripts,function(s){ dir <- file.path(base,tools::file_path_sans_ext(basename(s))); dir.create(dir); setwd(dir); as.integer(system2(rb,shQuote(c('--vanilla',s)),stdout=file.path(dir,'stdout.log'),stderr=file.path(dir,'stderr.log'))) },integer(1))
    write.csv(data.frame(script=basename(scripts),exit=status),file.path(ev,'example_runs.csv'),row.names=FALSE)
    if(length(scripts)!=22L || any(status!=0L)) return(fail('One or more standalone examples failed or are missing.'))
    return(pass('22 standalone example scripts executed. Help examples are checked by R CMD check.'))
  }
  if(id=='vignettes') {
    src <- list.files(file.path(pkg,'vignettes'),pattern='\\.Rmd$',full.names=TRUE)
    loc <- system.file('doc',package='mixRSMflow'); rendered <- if(nzchar(loc)) list.files(loc,pattern='\\.(html|pdf)$',ignore.case=TRUE) else character()
    t <- data.frame(vignette=basename(src),rendered=tools::file_path_sans_ext(basename(src)) %in% tools::file_path_sans_ext(rendered),eval_false_lines=vapply(src,function(f) sum(grepl('eval\\s*=\\s*FALSE|eval:\\s*false',readLines(f,warn=FALSE),ignore.case=TRUE)),integer(1)))
    write.csv(t,file.path(ev,'vignette_render_inventory.csv'),row.names=FALSE)
    if(length(src)!=33L || !all(t$rendered)) return(fail('33 rendered installed vignettes not found.'))
    dir.create(file.path(ev,'rendered_vignettes')); file.copy(list.files(loc,full.names=TRUE),file.path(ev,'rendered_vignettes'),recursive=TRUE)
    return(pass('33 rendered vignettes found; disabled chunks require manual review M03.'))
  }
  if(id=='external') {
    old <- setwd(ev); on.exit(setwd(old),add=TRUE)
    source(file.path(pkg,'inst','scripts','compare-optimality-03C.R'),local=new.env(parent=globalenv()))
    t <- read.csv(file.path(ev,'external-optimality-comparison.csv'))
    if(nrow(t)!=3L || !all(t$status=='OK') || any(!is.finite(t$D))) return(review('External comparator unavailable or not comparable; inspect common-support policy.'))
    return(pass('External comparator results obtained; scientific interpretation remains manual.'))
  }
  if(id=='graphics_export') {
    dest <- file.path(ev,'visual_review'); dir.create(dest)
    d <- data.frame(A=rep(seq(0,1,length.out=5),each=3)); d$B <- 1-d$A; d$y <- with(d,2*A+4*B+3*A*B)+rep(c(-.1,0,.1),5)
    f <- mix_fit('y',d,mix_spec(c('A','B')),model='scheffe_quadratic')
    p <- mix_plot(f,'binary_confidence',language='pt')
    for(ext in c('pdf','svg','png','tiff')) mix_export_plot(p,file.path(dest,paste0('binary.',ext)),dpi=600)
    mix_export_plot(mix_interactive(p),file.path(dest,'binary.html'))
    t <- mix_table(f,'coefficients',language='pt'); ta <- list(t,mix_table(f,'anova',language='pt'))
    for(ext in c('docx','xlsx','html','tex','rds')) mix_export_table(ta,file.path(dest,paste0('tables.',ext)))
    mix_export_table(t,file.path(dest,'table.csv'))
    if(!identical(readRDS(file.path(dest,'tables.rds')),ta)) stop('RDS roundtrip mismatch.')
    raw <- openxlsx::read.xlsx(file.path(dest,'tables.xlsx'),sheet='001_raw')
    if(!isTRUE(all.equal(raw$estimate,t$data$estimate,tolerance=1e-12))) stop('XLSX numeric roundtrip mismatch.')
    if(!'word/document.xml' %in% utils::unzip(file.path(dest,'tables.docx'),list=TRUE)$Name) stop('DOCX structure missing.')
    mix_report(f,file.path(dest,'report.qmd'),format='quarto',auto_optimize=FALSE,language='pt')
    mix_report(f,file.path(dest,'report.docx'),format='docx',auto_optimize=FALSE,language='pt')
    app <- run_mixrsm_app(launch=FALSE); if(!inherits(app,'shiny.appobj')) stop('Shiny app construction failed.')
    # Store additional graphical evidence from interdisciplinary scripts.
    for(s in c('workflow-agronomy-11B.R','workflow-food-11B.R','workflow-industrial-11B.R')) {
      env <- new.env(parent=globalenv()); sys.source(file.path(pkg,'inst','examples',s),envir=env)
      mix_export_plot(env$p,file.path(dest,paste0(tools::file_path_sans_ext(s),'.pdf')))
    }
    expected <- c('binary.pdf','binary.svg','binary.png','binary.tiff','binary.html','tables.docx','tables.xlsx','tables.html','tables.tex','tables.rds','table.csv','report.qmd','report.docx','workflow-agronomy-11B.pdf','workflow-food-11B.pdf','workflow-industrial-11B.pdf')
    files <- file.path(dest,expected); if(any(!file.exists(files)) || any(file.info(files)$size<=0)) stop('Missing/empty output artifact.')
    quarto <- Sys.which('quarto')
    if(!nzchar(quarto)) return(review('Static files created; Quarto CLI unavailable. Visual and Shiny review required.'))
    old <- setwd(dest); on.exit(setwd(old),add=TRUE)
    status <- system2(quarto,shQuote(c('render','report.qmd','--to','html')))
    if(!identical(as.integer(status),0L) || !file.exists('report.html')) return(fail('Quarto rendering failed.'))
    return(pass('Export artifacts and numeric roundtrip checked; manual visual/Shiny review required M04/M05.'))
  }
  stop('Unknown stage: ',id)
}
warnings <- character()
result <- tryCatch(withCallingHandlers(run_stage(),warning=function(w) warnings <<- c(warnings,conditionMessage(w))),error=function(e) fail(conditionMessage(e)))
if(length(warnings)) { writeLines(warnings,file.path(ev,paste0(id,'_child_warnings.txt'))); if(result$status=='PASS') result <- review(paste(result$detail,'Warnings recorded.')) }
write.csv(as.data.frame(result,stringsAsFactors=FALSE),file.path(ev,paste0(id,'_result.csv')),row.names=FALSE)
