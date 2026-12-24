# Formatting never modifies the underlying numeric data.
.mix_table_format <- function(x, digits, p_digits, language, missing, semantic=TRUE) {
  decimal <- if (language == "pt") "," else "."
  out <- lapply(seq_along(x), function(i) {
    z <- x[[i]]
    if (!is.numeric(z)) {
      a <- as.character(z); a[is.na(z)] <- missing; return(a)
    }
    a <- rep(missing, length(z)); ok <- is.finite(z)
    a[is.nan(z)] <- "NaN"; a[is.infinite(z) & z > 0] <- "Inf"
    a[is.infinite(z) & z < 0] <- "-Inf"
    if (semantic && names(x)[i] %in% c("p_value","p_adjusted","p_equivalence","p_equivalence_adjusted")) {
      cutoff <- 10^(-p_digits)
      a[ok] <- formatC(z[ok], format="f", digits=p_digits, decimal.mark=decimal)
      tiny <- ok & z >= 0 & z < cutoff
      a[tiny] <- paste0("< ", formatC(cutoff, format="f", digits=p_digits, decimal.mark=decimal))
    } else if (is.integer(z) || (semantic && names(x)[i] %in% c("df","n","p","id",".row",".run",".block",".whole_plot",".subplot","count","denominator","candidate_id","replicate"))) {
      a[ok] <- formatC(z[ok], format="f", digits=0, decimal.mark=decimal)
    } else {
      a[ok] <- formatC(z[ok], format="f", digits=digits, decimal.mark=decimal)
      tiny <- ok & z != 0 & abs(z) < .5*10^(-digits)
      a[tiny] <- formatC(z[tiny], format="e", digits=digits, decimal.mark=decimal)
    }
    a
  })
  names(out) <- names(x)
  as.data.frame(out, check.names=FALSE, stringsAsFactors=FALSE)
}

#' Scientific tables for mixture analysis results
#' @param object A mix_design, mix_design_evaluation, mix_fit, mix_diagnostics,
#'   or list of comparable mix_fit objects; also structured fits, effects, bootstrap,
#'   optimization, compromise and conformity results. See details.
#' @param type Table kind; auto selects a default according to object class.
#' @param level Pointwise coefficient confidence level; existing result intervals retain their original level.
#' @param digits Decimal places for display only (0 to 12).
#' @param p_digits Decimal places and reporting threshold for p-values (1 to 12).
#' @param language Display language: English or Portuguese.
#' @param replicate_by Replication columns forwarded to mix_anova.
#' @param criterion Optional ordering criterion forwarded to mix_compare.
#' @param units Named character vector of display units, keyed by raw column names.
#' @param title Optional table title.
#' @param missing Display token for NA (not NaN or Inf).
#' @return A mix_table object with unrounded data, formatted display, title,
#'   notes, units and metadata. No export or model refitting is performed.
#' @examples
#' sp <- mix_spec(c("A", "B"))
#' d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
#' d$B <- 1 - d$A
#' d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
#' f <- mix_fit("y", d, sp)
#' tab <- mix_table(f, "coefficients", language = "pt")
#' tab$data
#' tab$display
#' @export
mix_table <- function(object, type="auto", level=.95, digits=4L, p_digits=4L,
                      language=c("en","pt"), replicate_by=NULL, criterion=NULL,
                      units=NULL, title=NULL, missing="NA") {
  language <- match.arg(language)
  types <- c("auto","design","design_summary","design_quality","anova","coefficients",
             "diagnostics","diagnostic_summary","comparison", .mix_decision_table_types())
  type <- match.arg(type,types)
  valid_int <- function(z,lo,hi) is.numeric(z) && length(z)==1L && is.finite(z) && z==floor(z) && z>=lo && z<=hi
  if (!valid_int(digits,0,12) || !valid_int(p_digits,1,12)) .mix_stop("Invalid display precision.")
  if (!is.numeric(level) || length(level)!=1L || !is.finite(level) || level<=0 || level>=1) .mix_stop("level must lie in (0,1).")
  if (!is.character(missing) || length(missing)!=1L || is.na(missing)) .mix_stop("missing must be a character scalar.")
  if (!is.null(title) && (!is.character(title) || length(title)!=1L || is.na(title))) .mix_stop("title must be a character scalar.")
  tr <- function(en,pt) if(language=="pt") pt else en
  isfit <- inherits(object,"mix_fit"); isdesign <- inherits(object,"mix_design")
  isevaluation <- inherits(object,"mix_design_evaluation"); isdiag <- inherits(object,"mix_diagnostics")
  if (type=="auto") type <- if(isfit) "coefficients" else if(isdesign) "design" else if(isevaluation) "design_quality" else if(isdiag) "diagnostics" else .mix_decision_default(object) %||% "comparison"
  notes <- character(); meta <- list(source_class=class(object), level=level)
  if (isfit) meta <- c(meta,list(response=object$response,model=object$model,engine=object$engine,link=object$family$link))
  semantic <- type != "design"; extra_title <- NULL
  if (type %in% .mix_decision_table_types()) {
    z <- .mix_decision_table(object,type,language)
    raw <- z$data; notes <- z$notes; meta <- z$metadata; semantic <- z$semantic; extra_title <- z$title
  } else if (type=="coefficients" && (inherits(object,"mix_fit_gls") || inherits(object,"mix_fit_mixed"))) {
    raw <- .mix_structured_coefficients(object,level)
    mixed <- inherits(object,"mix_fit_mixed")
    meta$interval_method <- if(mixed) "asymptotic_wald_normal" else "approximate_t_n_minus_p"
    meta$response <- object$response; meta$model <- object$model
    meta$singular <- object$singular; meta$convergence <- object$convergence
    notes <- if(mixed) tr("Asymptotic normal Wald intervals for fixed effects on the fitted linear predictor scale; no small-sample degrees of freedom correction.","Intervalos normais assint\u00f3ticos de Wald para efeitos fixos na escala do preditor linear; sem corre\u00e7\u00e3o de graus de liberdade para pequenas amostras.") else tr("Approximate t intervals using n-p residual degrees of freedom and fitted GLS covariance; covariance parameters are estimated.","Intervalos t aproximados com n-p graus de liberdade residuais e covari\u00e2ncia GLS ajustada; os par\u00e2metros de covari\u00e2ncia s\u00e3o estimados.")
  } else if (type %in% c("design","design_summary")) {
    d <- if(isdesign) object else if(isfit) object$design else NULL
    if (!inherits(d,"mix_design")) .mix_stop("A mix_design (or a fit retaining its design) is required.")
    meta <- c(meta,list(design_type=d$type,mixture_total=d$spec$total,components=d$spec$components))
    if (type=="design") raw <- d$data else {
      raw <- data.frame(metric=c("runs","distinct_compositions","components","mixture_total"),
                        value=c(nrow(d$data),nrow(unique(d$data[d$spec$components])),length(d$spec$components),d$spec$total))
      if (".block" %in% names(d$data)) raw <- rbind(raw,data.frame(metric="block_labels",value=length(unique(d$data$.block))))
      if (".whole_plot" %in% names(d$data)) {
        k <- intersect(c(".block",".whole_plot"),names(d$data))
        raw <- rbind(raw,data.frame(metric="whole_plot_ids",value=nrow(unique(d$data[k]))))
      }
    }
    notes <- tr("Original run order and composition units are retained. Distinct compositions are not necessarily independent experimental units.","A ordem dos ensaios e as unidades originais da composi\u00e7\u00e3o s\u00e3o preservadas. Composi\u00e7\u00f5es distintas n\u00e3o s\u00e3o necessariamente unidades experimentais independentes.")
  } else if (type=="design_quality") {
    if (!isevaluation) .mix_stop("Supply a mix_design_evaluation obtained with mix_design_eval().")
    raw <- data.frame(metric=names(object$measures),value=as.numeric(object$measures),
                      unscaled=as.numeric(object$unscaled_measures[match(names(object$measures),names(object$unscaled_measures))]))
    if (!is.null(object$relative_efficiency)) raw$relative_efficiency <- as.numeric(object$relative_efficiency[match(raw$metric,names(object$relative_efficiency))])
    raw$absolute_efficiency <- as.numeric(object$absolute_efficiency[match(raw$metric,names(object$absolute_efficiency))])
    meta <- c(meta,list(model=object$model,n=object$n,p=object$p,rank=object$rank,evaluation_method=object$evaluation_method,integration_mc_se=object$integration_mc_se))
    notes <- c(tr("D, A, I, G and E use normalized information M = X'X/n; G uses finite evaluation support.","D, A, I, G e E usam a informa\u00e7\u00e3o normalizada M = X'X/n; G usa suporte finito de avalia\u00e7\u00e3o."),
               tr("Efficiencies are ratios, not percentages; unavailable measures remain NA.","Efici\u00eancias s\u00e3o raz\u00f5es, n\u00e3o porcentagens; medidas indispon\u00edveis permanecem NA."))
  } else if (type=="anova") {
    if (!isfit) .mix_stop("ANOVA/deviance requires a classical mix_fit.")
    raw <- mix_anova(object,replicate_by=replicate_by)
    meta$total_type <- attr(raw,"total_type")
    if (object$engine=="glm") {
      raw <- data.frame(source=raw$source,df=raw$df,deviance=raw$SS)
      notes <- tr("Residual deviance only; not a Gaussian ANOVA or a sequential test of terms.","Somente deviance residual; n\u00e3o \u00e9 ANOVA gaussiana nem teste sequencial dos termos.")
    } else {
      notes <- c(tr("Residual is partitioned into lack of fit and pure error; do not sum all rows.","O res\u00edduo \u00e9 decomposto em falta de ajuste e erro puro; n\u00e3o somar todas as linhas."),
                 paste0(tr("Total sum of squares: ","Soma de quadrados total: "),if(identical(meta$total_type,"centered")) tr("centered","centrada") else tr("uncentered","n\u00e3o centrada")),
                 tr("F tests assume the fitted independent Gaussian error model; undefined tests remain NA.","Os testes F pressup\u00f5em o modelo gaussiano independente ajustado; testes indefinidos permanecem NA."))
    }
  } else if (type=="coefficients") {
    if (!isfit) .mix_stop("Coefficient inference requires a classical mix_fit; structured models are not yet supported.")
    b <- object$coefficients; se <- sqrt(diag(object$vcov)); df <- object$df_residual
    gaussian <- object$engine=="lm"
    crit <- if(gaussian) if(df>0) stats::qt((1+level)/2,df) else NA_real_ else stats::qnorm((1+level)/2)
    stat <- b/se
    p <- if(gaussian) if(df>0) 2*stats::pt(abs(stat),df,lower.tail=FALSE) else rep(NA_real_,length(b)) else 2*stats::pnorm(abs(stat),lower.tail=FALSE)
    raw <- data.frame(term=names(b),estimate=unname(b),std_error=unname(se),statistic=unname(stat),
                      df=if(gaussian) df else NA_real_,p_value=unname(p),
                      conf_low=unname(b-crit*se),conf_high=unname(b+crit*se),row.names=NULL)
    meta$interval_method <- if(gaussian) "pointwise_t" else "pointwise_wald_normal"
    notes <- if(gaussian) tr("Pointwise t intervals; coefficients use the fitted basis and original composition scale.","Intervalos t pontuais; coeficientes na base ajustada e na escala original da composi\u00e7\u00e3o.") else tr("Asymptotic normal Wald inference on the link scale, not response-scale effects.","Infer\u00eancia assint\u00f3tica normal de Wald na escala do preditor linear, n\u00e3o efeitos na escala da resposta.")
  } else if (type %in% c("diagnostics","diagnostic_summary")) {
    dg <- if(isfit) mix_diagnose(object) else if(isdiag) object else NULL
    if (is.null(dg)) .mix_stop("Supply a mix_fit or mix_diagnostics.")
    meta <- c(meta,list(warnings=dg$warnings,n=dg$n,p=dg$p,rank=dg$rank))
    if (type=="diagnostics") raw <- dg$observations else {
      mx <- function(z) if(any(!is.na(z))) max(z,na.rm=TRUE) else NA_real_
      raw <- data.frame(metric=c("n","p","rank","condition_number","max_leverage","max_cooks_distance"),
                        value=c(dg$n,dg$p,dg$rank,dg$condition_number,mx(dg$observations$leverage),mx(dg$observations$cooks_distance)))
    }
    notes <- c(tr("Rows refer to the fitted-data order; residual definitions follow mix_diagnose. Diagnostics do not automatically exclude observations.","As linhas seguem a ordem dos dados ajustados; os res\u00edduos seguem mix_diagnose. Diagn\u00f3sticos n\u00e3o excluem observa\u00e7\u00f5es automaticamente."),dg$warnings)
  } else {
    fits <- if(isfit) list(object) else object
    if (!is.list(fits) || !length(fits) || !all(vapply(fits,inherits,logical(1),"mix_fit"))) .mix_stop("Comparison requires a mix_fit or list of comparable mix_fit objects; also structured fits, effects, bootstrap,
#'   optimization, compromise and conformity results. See details.")
    raw <- do.call(mix_compare,c(unname(fits),list(criterion=criterion)))
    if (!is.null(names(fits))) raw$label <- names(fits)[raw$id]
    notes <- c(tr("AIC/BIC and PRESS have model-specific availability; missing values are not zero.","AIC/BIC e PRESS t\u00eam disponibilidade dependente do modelo; valores ausentes n\u00e3o s\u00e3o zero."),
               tr("RMSE is unweighted; PRESS and R-squared use fit weights for Gaussian models. R-squared definitions must agree for comparison.","RMSE n\u00e3o ponderado; PRESS e R\u00b2 usam os pesos do ajuste gaussiano. Comparar R\u00b2 apenas quando suas defini\u00e7\u00f5es coincidirem."))
  }
  if (!is.null(units)) {
    if (!is.character(units) || is.null(names(units)) || anyNA(units) || anyNA(names(units)) || anyDuplicated(names(units)) || !all(names(units) %in% names(raw))) .mix_stop("units must be a named character vector keyed by table columns.")
  }
  display <- .mix_table_format(raw,digits,p_digits,language,missing,semantic=semantic)
  if (language=="pt" && semantic) {
    labels <- c(component="Componente",proportion="Propor\u00e7\u00e3o",response="Resposta",prediction="Predi\u00e7\u00e3o",desirability="Desejabilidade",weight="Peso",estimand="Estimando",lower="Limite inferior",upper="Limite superior",status="Situa\u00e7\u00e3o",count="Contagem",denominator="Denominador",frequency="Frequ\u00eancia",rate="Frequ\u00eancia",mcse="EP Monte Carlo",source="Fonte",df="GL",SS="SQ",MS="QM",p_value="Valor p",deviance="Deviance",term="Termo",estimate="Estimativa",std_error="Erro padr\u00e3o",statistic="Estat\u00edstica",conf_low="IC inferior",conf_high="IC superior",metric="Indicador",value="Valor",unscaled="N\u00e3o normalizado",relative_efficiency="Efici\u00eancia relativa",absolute_efficiency="Efici\u00eancia absoluta",fitted="Ajustado",residual="Res\u00edduo",leverage="Alavancagem",cooks_distance="Dist\u00e2ncia de Cook",standardized_residual="Res\u00edduo padronizado",studentized_deleted="Res\u00edduo studentizado externo",press_residual="Res\u00edduo PRESS",model="Modelo",engine="Motor",condition_number="N\u00famero de condi\u00e7\u00e3o",R2_adjusted="R\u00b2 ajustado",R2_predicted="R\u00b2 predito",R2_type="Tipo de R\u00b2",label="R\u00f3tulo")
    if ("source" %in% names(raw)) {
      s <- c(Regression="Regress\u00e3o",Residual="Res\u00edduo",`Lack of fit`="Falta de ajuste",`Pure error`="Erro puro",Total="Total",`Residual deviance`="Deviance residual")
      hit <- display$source %in% names(s); display$source[hit] <- unname(s[display$source[hit]])
    }
    if ("metric" %in% names(raw)) {
      m <- c(runs="Ensaios",distinct_compositions="Composi\u00e7\u00f5es distintas",components="Componentes",mixture_total="Total da mistura",block_labels="R\u00f3tulos de blocos",whole_plot_ids="Identificadores de parcelas principais",rank="Posto",condition_number="N\u00famero de condi\u00e7\u00e3o",max_leverage="Alavancagem m\u00e1xima",max_cooks_distance="Dist\u00e2ncia de Cook m\u00e1xima")
      hit <- display$metric %in% names(m); display$metric[hit] <- unname(m[display$metric[hit]])
    }
    hit <- names(display) %in% names(labels); names(display)[hit] <- unname(labels[names(display)[hit]])
  }
  if (length(units)) {
    i <- match(names(units),names(raw)); names(display)[i] <- paste0(names(display)[i]," (",units,")")
  }
  if (semantic && any(c("p_value","p_adjusted","p_equivalence","p_equivalence_adjusted") %in% names(raw))) notes <- c(notes,tr("Very small p-values, including numerical underflow to zero, are displayed below the reporting threshold; raw values are retained.","Valores p muito pequenos, inclusive zeros num\u00e9ricos por subfluxo, s\u00e3o exibidos abaixo do limiar de apresenta\u00e7\u00e3o; os valores originais s\u00e3o preservados."))
  titles_en <- c(design="Experimental runs",design_summary="Design summary",design_quality="Design quality",anova="ANOVA / residual deviance",coefficients="Model coefficients",diagnostics="Observation diagnostics",diagnostic_summary="Diagnostic summary",comparison="Model comparison")
  titles_pt <- c(design="Ensaios experimentais",design_summary="Resumo do delineamento",design_quality="Qualidade do delineamento",anova="ANOVA / deviance residual",coefficients="Coeficientes do modelo",diagnostics="Diagn\u00f3sticos por observa\u00e7\u00e3o",diagnostic_summary="Resumo dos diagn\u00f3sticos",comparison="Compara\u00e7\u00e3o de modelos")
  structure(list(data=raw,display=display,title=title %||% extra_title %||% unname(tr(titles_en,titles_pt)[type]),notes=notes,
                 units=units,type=type,language=language,digits=digits,p_digits=p_digits,metadata=meta),class="mix_table")
}

#' @rdname mix_table
#' @param x A mix_table object.
#' @param ... Passed to print.data.frame.
#' @export
print.mix_table <- function(x, ...) {
  cat(x$title,"\n\n"); print(x$display,row.names=FALSE,...)
  if(length(x$notes)) cat("\n",paste(x$notes,collapse="\n"),"\n",sep="")
  invisible(x)
}
