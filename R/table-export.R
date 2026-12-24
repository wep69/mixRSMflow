# Export presentation separately from machine-readable numeric data.
.mix_export_tables <- function(object) {
  if(inherits(object,"mix_table")) object <- list(object)
  if(!is.list(object)||!length(object)||!all(vapply(object,inherits,logical(1),"mix_table"))) .mix_stop("Supply a mix_table or a nonempty list of mix_table objects.")
  for(t in object) if(!is.data.frame(t$data)||!is.data.frame(t$display)||ncol(t$data)==0L||!identical(dim(t$data),dim(t$display))) .mix_stop("Invalid table structure.")
  object
}

.mix_export_escape <- function(x, mode=c("html","latex","markdown")) {
  mode <- match.arg(mode); x <- enc2utf8(as.character(x)); x[is.na(x)] <- "NA"
  map <- switch(mode,html=c("&"="&amp;","<"="&lt;",">"="&gt;",'"'="&quot;","'"="&#39;","\n"="<br>","\r"=" "),
    latex=c("\\"="\\textbackslash{}","{"="\\{","}"="\\}","$"="\\$","&"="\\&","#"="\\#","%"="\\%","_"="\\_","^"="\\textasciicircum{}","~"="\\textasciitilde{}","\n"=" ","\r"=" "),
    markdown=c("&"="&amp;","<"="&lt;",">"="&gt;","|"="&#124;","\\"="&#92;","`"="&#96;","*"="&#42;","_"="&#95;","["="&#91;","]"="&#93;","#"="&#35;","$"="&#36;","!"="&#33;","~"="&#126;","\n"=" ","\r"=" "))
  vapply(strsplit(x,"",fixed=TRUE),function(z) {i<-match(z,names(map)); z[!is.na(i)]<-unname(map[i[!is.na(i)]]); paste0(z,collapse="")},character(1),USE.NAMES=FALSE)
}

.mix_table_markup <- function(t,mode=c("html","latex","markdown")) {
  mode<-match.arg(mode); e<-function(x) .mix_export_escape(x,mode); d<-t$display
  title<-e(t$title); notes<-e(t$notes); hdr<-e(names(d)); rows<-lapply(seq_len(nrow(d)),function(i)e(unlist(d[i,,drop=FALSE],use.names=FALSE)))
  if(mode=="html") return(paste(c("<section>",paste0("<h2>",title,"</h2>"),"<table><thead><tr>",paste0('<th scope="col">',hdr,"</th>"),"</tr></thead><tbody>",vapply(rows,function(r)paste0("<tr>",paste0("<td>",r,"</td>",collapse=""),"</tr>"),character(1)),"</tbody></table>",paste0("<p>",notes,"</p>"),"</section>"),collapse="\n"))
  if(mode=="latex") return(paste(c(paste0("\\paragraph{",title,"}"),paste0("\\begin{tabular}{",paste(ifelse(vapply(t$data,is.numeric,logical(1)),"r","l"),collapse=""),"}"),"\\hline",paste0(paste(hdr,collapse=" & ")," \\\\"),"\\hline",vapply(rows,function(r)paste0(paste(r,collapse=" & ")," \\\\"),character(1)),"\\hline","\\end{tabular}","\\par",notes,"\\par"),collapse="\n"))
  line<-function(r)paste0("| ",paste(r,collapse=" | ")," |")
  paste(c(paste0("### ",title),"",line(hdr),line(rep("---",length(hdr))),vapply(rows,line,character(1)),"",notes,""),collapse="\n")
}

.mix_csv_text <- function(x,safe_csv) {
  x<-enc2utf8(as.character(x)); missing<-is.na(x); x[missing]<-""
  # Protect text fields (not signed numeric values) when opened as a spreadsheet.
  if(safe_csv) {i<-grepl("^[[:space:]]*[=+@-]|^[\\t\\r\\n]",x,perl=TRUE); x[i]<-paste0("'",x[i])}
  x<-paste0('"',gsub('"','""',x,fixed=TRUE),'"'); x[missing]<-"NA"; x
}

.mix_csv_lines <- function(d,safe_csv) {
  fields<-lapply(d,function(z) {
    if(is.numeric(z)&&!is.object(z)) {a<-sub(",",".",sprintf("%.17g",z),fixed=TRUE); a[is.na(z)&!is.nan(z)]<-"NA"; a}
    else if(is.logical(z)) as.character(z) else .mix_csv_text(z,safe_csv)
  })
  c(paste(.mix_csv_text(names(d),safe_csv),collapse=","),vapply(seq_len(nrow(d)),function(i)paste(vapply(fields,function(z)z[i],character(1)),collapse=","),character(1)))
}

.mix_table_meta_lines <- function(t) {
  # dput is readable and preserves nested metadata structure in text, without evaluation.
  c(paste0("Type: ",t$type),paste0("Language: ",t$language),paste0("Title: ",t$title),"Notes:",t$notes,"Units:",capture.output(dput(t$units)),"Metadata:",capture.output(dput(t$metadata)))
}

#' Convert a scientific table to an optional presentation backend
#' @param object A single mix_table object.
#' @param backend Presentation backend (flextable or gt).
#' @return A flextable or gt table. The input object retains raw numerical data.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' if (requireNamespace("flextable", quietly = TRUE)) {
#'   mix_as_table(mix_table(f), "flextable")
#' }
#' @export
mix_as_table <- function(object,backend=c("flextable","gt")) {
  backend<-match.arg(backend); tt<-.mix_export_tables(object)
  if(length(tt)!=1L) .mix_stop("Supply a single table.")
  t<-tt[[1L]]; d<-t$display
  if(anyDuplicated(names(d))) .mix_stop("Presentation column labels must be unique for this backend.")
  if(!requireNamespace(backend,quietly=TRUE)) .mix_stop(paste("Install",backend,"for this presentation backend."))
  if(backend=="flextable") {
    p<-flextable::flextable(d); p<-flextable::theme_booktabs(p)
    p<-flextable::add_header_lines(p,values=t$title)
    if(length(t$notes)) p<-flextable::add_footer_lines(p,values=t$notes)
    return(flextable::autofit(p))
  }
  p<-gt::gt(d); p<-gt::tab_header(p,title=t$title)
  for(note in t$notes) p<-gt::tab_source_note(p,source_note=note)
  p
}

#' Export scientific tables without refitting or resampling
#' @param object A mix_table or list of mix_table objects.
#' @param file Output path with extension csv, xlsx, docx, html, tex, md or rds.
#' @param overwrite Allow replacement of an existing file.
#' @param safe_csv Prefix potentially executable spreadsheet text with an apostrophe in CSV. Set FALSE only for trusted machine interchange.
#' @return Invisibly, the output path. CSV contains one raw table; XLSX includes raw, display and metadata sheets for each table. RDS preserves exact R objects. Other formats use display values.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' path <- tempfile(fileext = ".rds")
#' tab <- mix_table(f)
#' mix_export_table(tab, path)
#' identical(readRDS(path), tab)
#' unlink(path)
#' @export
mix_export_table <- function(object,file,overwrite=FALSE,safe_csv=TRUE) {
  tabs<-.mix_export_tables(object)
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||!dir.exists(dirname(file))||dir.exists(file)) .mix_stop("Provide a valid file path in an existing directory.")
  if(!is.logical(overwrite)||length(overwrite)!=1L||is.na(overwrite)||!is.logical(safe_csv)||length(safe_csv)!=1L||is.na(safe_csv)) .mix_stop("Invalid logical export options.")
  if(file.exists(file)&&!overwrite) .mix_stop("Output already exists; use overwrite=TRUE.")
  ext<-tolower(tools::file_ext(file)); if(!ext %in% c("csv","xlsx","docx","html","tex","md","rds")) .mix_stop("Unsupported table export extension.")
  if(ext=="csv"&&length(tabs)!=1L) .mix_stop("CSV supports one table per file; use XLSX or RDS for multiple tables.")
  tmp<-tempfile(pattern="mix-table-",tmpdir=dirname(file),fileext=paste0(".",ext)); on.exit(unlink(tmp),add=TRUE)
  if(ext=="csv") writeLines(enc2utf8(.mix_csv_lines(tabs[[1L]]$data,safe_csv)),tmp,useBytes=TRUE)
  if(ext=="rds") saveRDS(object,tmp)
  if(ext %in% c("html","tex","md")) {
    mode<-switch(ext,html="html",tex="latex",md="markdown"); body<-vapply(tabs,.mix_table_markup,character(1),mode=mode)
    if(ext=="html") body<-c('<!doctype html><html><head><meta charset="utf-8"><title>mixRSMflow</title><style>body{font:15px system-ui,sans-serif;margin:2rem}table{border-collapse:collapse}th,td{padding:.4em .7em;border-bottom:1px solid #ccc;text-align:left}th{border-top:2px solid #333}section{margin-bottom:2rem}p{max-width:80ch}</style></head><body>',body,"</body></html>")
    writeLines(enc2utf8(body),tmp,useBytes=TRUE)
  }
  if(ext=="docx") {
    if(!requireNamespace("officer",quietly=TRUE)||!requireNamespace("flextable",quietly=TRUE)) .mix_stop("Install officer and flextable for DOCX export.")
    doc<-officer::read_docx()
    for(t in tabs) doc<-flextable::body_add_flextable(doc,value=mix_as_table(t,"flextable"))
    print(doc,target=tmp)
  }
  if(ext=="xlsx") {
    if(!requireNamespace("openxlsx",quietly=TRUE)) .mix_stop("Install openxlsx for XLSX export.")
    wb<-openxlsx::createWorkbook(); header<-openxlsx::createStyle(textDecoration="bold")
    for(i in seq_along(tabs)) {
      t<-tabs[[i]]; raw<-t$data; sheets<-paste0(sprintf("%03d",i),c("_raw","_display","_metadata"))
      if(nrow(raw)>1048575L||ncol(raw)>16384L) .mix_stop("Table exceeds Excel worksheet limits.")
      for(s in sheets) openxlsx::addWorksheet(wb,s)
      special<-list()
      for(j in seq_along(raw)) if(is.numeric(raw[[j]])&&!is.object(raw[[j]])) {
        k<-which(is.nan(raw[[j]])|is.infinite(raw[[j]])); if(length(k)) {special[[as.character(j)]]<-list(rows=k,values=as.character(raw[[j]][k])); raw[[j]][k]<-NA_real_}
      }
      openxlsx::writeData(wb,sheets[1L],raw,headerStyle=header,keepNA=FALSE)
      for(j in names(special)) for(k in seq_along(special[[j]]$rows)) openxlsx::writeData(wb,sheets[1L],special[[j]]$values[k],startCol=as.integer(j),startRow=special[[j]]$rows[k]+1L,colNames=FALSE)
      openxlsx::writeData(wb,sheets[2L],t$display,headerStyle=header)
      openxlsx::writeData(wb,sheets[3L],data.frame(metadata=c(.mix_table_meta_lines(t),"Excel numeric precision is limited; use RDS for exact R objects or CSV for binary64 round-trip text. NA cells are blank; Inf/-Inf/NaN are text.")),headerStyle=header)
      for(s in sheets[1:2]) openxlsx::freezePane(wb,s,firstRow=TRUE)
    }
    openxlsx::saveWorkbook(wb,tmp,overwrite=TRUE)
  }
  if(!file.copy(tmp,file,overwrite=overwrite)) .mix_stop("Unable to write export file.")
  invisible(file)
}

#' Export an analysis bundle of tables and existing plots
#' @param tables A mix_table or list of tables.
#' @param directory Existing output directory; a new bundle subdirectory is created.
#' @param plots Optional list of ggplot or htmlwidget objects.
#' @param table_format Table export extension, except CSV (multiple tables supported).
#' @param plot_format Static plot extension: pdf, svg, png or tiff; widgets use HTML.
#' @param width,height Plot dimensions in inches.
#' @param dpi Raster resolution.
#' @return Invisibly, bundle directory. Numbered filenames avoid collisions. Raw tables are also saved as RDS.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' dest <- mix_export_bundle(list(mix_table(f)), tempdir(),
#'   plots = list(mix_plot(f, "binary_response")))
#' list.files(dest)
#' unlink(dest, recursive = TRUE)
#' @export
mix_export_bundle <- function(tables,directory,plots=list(),table_format="html",plot_format="pdf",width=7,height=6,dpi=300) {
  tabs<-.mix_export_tables(tables)
  table_format<-match.arg(table_format,c("html","docx","xlsx","tex","md","rds")); plot_format<-match.arg(plot_format,c("pdf","svg","png","tiff"))
  if(!is.character(directory)||length(directory)!=1L||is.na(directory)||!dir.exists(directory)||!is.list(plots)) .mix_stop("Supply an existing directory and a list of plots.")
  if(!all(vapply(plots,function(p)inherits(p,"ggplot")||inherits(p,"htmlwidget"),logical(1)))) .mix_stop("Bundle plots must be ggplot or htmlwidget objects.")
  dest<-tempfile("mixRSMflow-",tmpdir=directory); if(!dir.create(dest)) .mix_stop("Unable to create bundle directory.")
  ok<-FALSE; on.exit(if(!ok)unlink(dest,recursive=TRUE),add=TRUE)
  mix_export_table(tabs,file.path(dest,paste0("tables.",table_format)))
  if(table_format!="rds") mix_export_table(tabs,file.path(dest,"tables.rds"))
  for(i in seq_along(plots)) mix_export_plot(plots[[i]],file.path(dest,paste0(sprintf("figure-%03d",i),".",if(inherits(plots[[i]],"htmlwidget"))"html" else plot_format)),width=width,height=height,dpi=dpi)
  writeLines(c("mixRSMflow analysis bundle",paste0("Table count: ",length(tabs)),paste0("Figure count: ",length(plots)),"RDS preserves original table data and metadata. Keep HTML widget assets with their HTML files.",capture.output(utils::sessionInfo())),file.path(dest,"README.txt"),useBytes=TRUE)
  ok<-TRUE; invisible(dest)
}
