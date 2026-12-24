#' Create a reproducible scientific mixture-analysis report
#'
#' @param object A mix_fit, mix_multi_fit, structured fit, or list containing fit,
#'   design, multi_fit, optimum and related artifacts.
#' @param file Output path. If omitted, Markdown source is returned (Quarto source if requested).
#' @param format markdown, html, docx, pdf, or quarto (QMD source, not rendered).
#' @param title Report title.
#' @param include_session Include session information.
#' @param tables Optional additional mix_table or list of mix_table objects.
#' @param language Language for generated headings and tables (en or pt).
#' @param digits Display precision of automatically generated tables.
#' @param auto_optimize Preserve legacy exploratory grid optimization when no optimum is supplied. Set FALSE to report only existing results.
#' @return A mix_report object containing Markdown/QMD source, output path,
#'   original table objects and any unavailable-section diagnostics. No statistical validation is implied.
#' @examples
#' sp <- mix_spec(c("A", "B", "C"))
#' d <- mix_demo_data("mixture", n_rep = 2, seed = 26)
#' fit <- mix_fit("response", d, sp)
#' mix_report(fit, format = "markdown", auto_optimize = FALSE)
#' @export
mix_report <- function(object,file=NULL,format=c("markdown","html","docx","pdf","quarto"),
                       title="mixRSMflow Scientific Analysis Report",include_session=TRUE,
                       tables=NULL,language=c("en","pt"),digits=4L,auto_optimize=TRUE) {
  format<-match.arg(format); language<-match.arg(language)
  tr<-function(en,pt) if(language=="pt") pt else en
  if(missing(title)) title<-tr("mixRSMflow Scientific Analysis Report","Relat\u00f3rio cient\u00edfico mixRSMflow")
  if(!is.character(title)||length(title)!=1L||is.na(title)) .mix_stop("Invalid report title.")
  if(!is.logical(auto_optimize)||length(auto_optimize)!=1L||is.na(auto_optimize)) .mix_stop("Invalid auto_optimize setting.")
  if(!is.numeric(digits)||length(digits)!=1L||!is.finite(digits)||digits<0||digits>12||digits!=floor(digits)) .mix_stop("Invalid display precision.")
  if(!is.list(object)) .mix_stop("Supply a fitted mixture model or analysis list.")
  isfit<-function(z) any(vapply(c("mix_fit","mix_fit_gls","mix_fit_mixed"),function(cl)inherits(z,cl),logical(1)))
  fit<-if(isfit(object))object else object[["fit"]]
  multi<-if(inherits(object,"mix_multi_fit"))object else object[["multi_fit"]]
  design<-if(!is.null(fit))fit[["design"]] %||% object[["design"]] else object[["design"]]
  optimum<-object[["optimum"]]
  if(!is.null(fit)&&!isfit(fit)) .mix_stop("Invalid fit object in analysis list.")
  if(!is.null(multi)&&!inherits(multi,"mix_multi_fit")) .mix_stop("Invalid multi_fit object in analysis list.")
  if(!isfit(fit)&&!inherits(multi,"mix_multi_fit")) .mix_stop("mix_report requires a fitted mixture model or a list containing fit/multi_fit.")
  e<-function(z) .mix_export_escape(z,"markdown"); h<-function(z) .mix_export_escape(z,"html")
  md<-c(paste0("# ",e(title)),""); html<-paste0("<h1>",h(title),"</h1>"); retained<-list(); unavailable<-character()
  heading<-function(z) {md<<-c(md,paste0("## ",e(z)),""); html<<-c(html,paste0("<h2>",h(z),"</h2>"))}
  paragraph<-function(z) {md<<-c(md,e(z),""); html<<-c(html,paste0("<p>",h(z),"</p>"))}
  add_table<-function(t) {retained[[length(retained)+1L]]<<-t; md<<-c(md,.mix_table_markup(t,"markdown"),""); html<<-c(html,.mix_table_markup(t,"html"))}
  attempt<-function(label,expr) tryCatch(expr,error=function(err){msg<-paste0(label,": ",conditionMessage(err)); unavailable<<-c(unavailable,msg); NULL})
  table_for<-function(z,type,label=NULL) {
    t<-attempt(type,mix_table(z,type=type,language=language,digits=digits,title=label)); if(!is.null(t))add_table(t)
  }
  simple_table<-function(d,label) add_table(structure(list(data=d,display=.mix_table_format(d,digits,4L,language,"NA",FALSE),title=label,notes=character(),units=NULL,type="report_context",language=language,metadata=list()),class="mix_table"))
  paragraph(paste0(tr("Generated: ","Gerado: "),base::format(Sys.time(),tz="UTC",usetz=TRUE)))
  heading(tr("Scientific scope","Escopo cient\u00edfico"))
  paragraph(tr("Results are from supplied fitted objects; scientific judgement and model validation remain necessary.","Os resultados prov\u00eam dos objetos ajustados fornecidos; a avalia\u00e7\u00e3o cient\u00edfica e a valida\u00e7\u00e3o do modelo continuam necess\u00e1rias."))
  if(!is.null(fit)) {
    heading(tr("Mixture specification","Especifica\u00e7\u00e3o da mistura"))
    paragraph(paste0(tr("Mixture total: ","Total da mistura: "),fit$spec$total))
    simple_table(data.frame(component=fit$spec$components,lower=unname(fit$spec$lower),upper=unname(fit$spec$upper)),tr("Component limits","Limites dos componentes"))
    heading(tr("Model","Modelo")); paragraph(paste(tr("Response:","Resposta:"),fit$response)); paragraph(paste(tr("Basis:","Base:"),fit$model))
    table_for(fit,"coefficients")
    if(inherits(fit,"mix_fit_mixed")) table_for(fit,"variance_components")
    if(!inherits(fit,"mix_fit_mixed")&&!inherits(fit,"mix_fit_gls")) {
      table_for(fit,"anova"); table_for(fit,"diagnostic_summary")
      if(is.null(optimum)&&auto_optimize) {
        paragraph(tr("Exploratory grid optimum computed with fixed seed 1001; not a global certificate.","\u00d3timo explorat\u00f3rio em malha calculado com semente 1001; sem certifica\u00e7\u00e3o global."))
        optimum<-attempt("optimization",mix_optimize(fit,method="grid",grid_resolution=20L,random_candidates=1000L,seed=1001L))
      }
    }
  }
  if(!is.null(multi)) {
    heading(tr("Multiple responses","M\u00faltiplas respostas"))
    for(nm in multi$responses) table_for(multi$fits[[nm]],"coefficients",paste(tr("Coefficients:","Coeficientes:"),nm))
  }
  if(!is.null(optimum)) {heading(tr("Bounded optimum","\u00d3timo restrito")); table_for(optimum,if(inherits(optimum,"mix_multiopt"))"desirability" else "optimum"); table_for(optimum,"optimum_summary")}
  if(inherits(design,"mix_design")) {
    heading(tr("Experimental design","Delineamento experimental")); table_for(design,"design_summary")
    ev<-attempt("design quality",mix_design_eval(design,model=if(!is.null(fit))fit$model else "scheffe_quadratic",resolution=12L))
    if(!is.null(ev))table_for(ev,"design_quality")
  }
  if(!is.null(tables)) {
    heading(tr("Additional scientific tables","Tabelas cient\u00edficas adicionais"))
    for(t in .mix_export_tables(tables)) add_table(t)
  }
  heading(tr("Limitations and audit","Limita\u00e7\u00f5es e auditoria"))
  paragraph(tr("Inference depends on the experimental structure and model assumptions. Finite-grid optimization does not certify a continuous global optimum.","A infer\u00eancia depende da estrutura experimental e dos pressupostos do modelo. A otimiza\u00e7\u00e3o em malha finita n\u00e3o certifica um \u00f3timo global cont\u00ednuo."))
  if(!is.null(fit))simple_table(mix_audit_trail(fit),tr("Audit trail","Trilha de auditoria"))
  if(length(unavailable)) {heading(tr("Unavailable sections","Se\u00e7\u00f5es indispon\u00edveis")); for(z in unavailable)paragraph(z)}
  if(isTRUE(include_session)) {heading(tr("Reproducibility","Reprodutibilidade")); s<-capture.output(utils::sessionInfo()); md<-c(md,"```",s,"```",""); html<-c(html,paste0("<pre>",paste(h(s),collapse="\n"),"</pre>"))}
  if(format=="quarto") md<-c("---","format: html","execute:","  enabled: false","---","",md)
  source<-paste(md,collapse="\n"); out<-structure(list(format=if(is.null(file)&&format!="quarto")"markdown" else format,source=source,file=NULL,tables=retained,unavailable=unavailable),class="mix_report")
  if(is.null(file))return(out)
  if(!is.character(file)||length(file)!=1L||is.na(file)||!dir.exists(dirname(file))||dir.exists(file)) .mix_stop("Invalid report output path.")
  file<-file.path(normalizePath(dirname(file),mustWork=TRUE),basename(file))
  if(format %in% c("markdown","quarto")) writeLines(enc2utf8(source),file,useBytes=TRUE)
  else if(format=="html") writeLines(enc2utf8(c('<!doctype html><html><head><meta charset="utf-8"><title>',h(title),'</title><style>body{font:15px system-ui,sans-serif;margin:2rem}table{border-collapse:collapse}th,td{padding:.4em .7em;border-bottom:1px solid #ccc;text-align:left}section{margin-bottom:2rem}pre{white-space:pre-wrap}</style></head><body>',html,"</body></html>")),file,useBytes=TRUE)
  else {
    if(!requireNamespace("rmarkdown",quietly=TRUE)) .mix_stop("Install rmarkdown and Pandoc for DOCX/PDF rendering; PDF also needs LaTeX.")
    # Fixed YAML only; user-supplied labels are escaped in the document body.
    tmp<-tempfile(fileext=".Rmd"); on.exit(unlink(tmp),add=TRUE)
    writeLines(enc2utf8(c("---",paste0("output: ",if(format=="docx")"word_document" else "pdf_document"),"---","",md)),tmp,useBytes=TRUE)
    rmarkdown::render(tmp,output_file=basename(file),output_dir=dirname(file),quiet=TRUE,envir=new.env(parent=baseenv()))
  }
  out$file<-file; invisible(out)
}

#' @export
print.mix_report <- function(x,...) {cat("<mix_report>",x$format,"\n");if(!is.null(x$file))cat("File:",x$file,"\n")else cat(substr(x$source,1,1200),if(nchar(x$source)>1200)"\n...\n" else "\n");invisible(x)}
