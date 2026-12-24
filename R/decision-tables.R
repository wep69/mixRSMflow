# Existing result objects are the source of truth; no resampling or reoptimization.
.mix_decision_table_types <- function() c(
  "effects","blending","importance","joint_importance","contrast","trace_bootstrap",
  "bootstrap","bootstrap_status","bootstrap_diagnostics","bootstrap_selection",
  "variance_components","variance_bootstrap","optimum","optimum_summary","optimum_interval","near_optimal",
  "desirability","overlay","pareto","compromise","sensitivity","conformity",
  "conformity_marginal","risk_selected","stability","residual_covariance")

.mix_decision_default <- function(object) {
  classes <- c(mix_effect="effects",mix_trace_bootstrap="trace_bootstrap",mix_bootstrap="bootstrap",
    mix_multi_bootstrap="bootstrap",mix_mixed_bootstrap="bootstrap",mix_optimum="optimum",
    mix_optimum_ci="optimum_interval",mix_multiopt="desirability",mix_conformity="conformity",
    mix_fit_mixed="coefficients",mix_fit_gls="coefficients")
  hit <- intersect(class(object),names(classes))
  if(length(hit)) return(unname(classes[hit[1L]]))
  NULL
}

.mix_structured_coefficients <- function(object,level) {
  mixed <- inherits(object,"mix_fit_mixed")
  if(mixed) {
    b <- lme4::fixef(object$fit); V <- as.matrix(stats::vcov(object$fit)); df <- NA_real_
  } else {
    b <- stats::coef(object$fit); V <- as.matrix(stats::vcov(object$fit)); df <- nrow(object$X)-length(b)
  }
  ids <- match(object$safe_names,names(b))
  if(anyNA(ids) || length(b)!=length(ids)) .mix_stop("Fixed-effect names do not match the fitted basis.")
  b <- b[ids]; V <- V[names(b),names(b),drop=FALSE]; se <- sqrt(diag(V)); stat <- b/se
  crit <- if(mixed) stats::qnorm((1+level)/2) else if(df>0) stats::qt((1+level)/2,df) else NA_real_
  p <- if(mixed) 2*stats::pnorm(abs(stat),lower.tail=FALSE) else if(df>0) 2*stats::pt(abs(stat),df,lower.tail=FALSE) else rep(NA_real_,length(b))
  data.frame(term=object$basis_names,estimate=unname(b),std_error=unname(se),statistic=unname(stat),df=df,
    p_value=unname(p),conf_low=unname(b-crit*se),conf_high=unname(b+crit*se),row.names=NULL)
}

.mix_decision_table <- function(object,type,language) {
  if(!is.list(object)) .mix_stop("Supply a mixture result object.")
  tr <- function(en,pt) if(language=="pt") pt else en
  has <- function(cls) inherits(object,cls)
  field <- function(n,cls=NULL) {
    if(!is.null(cls) && !any(vapply(cls,has,logical(1)))) .mix_stop("Incompatible object for this table type.")
    if(!is.list(object) || !is.data.frame(object[[n]])) .mix_stop(paste("Table unavailable:",n))
    object[[n]]
  }
  require_fields <- function(n) if(!is.list(object) || !all(n %in% names(object))) .mix_stop("Incompatible result structure for this table type.")
  boot <- any(vapply(c("mix_bootstrap","mix_multi_bootstrap","mix_mixed_bootstrap"),has,logical(1)))
  meta <- list(source_class=class(object),level=object$level,method=object$method,interval=object$interval,
               B=object$B,successful=object$successful,feasible=object$feasible)
  notes <- character(); semantic <- TRUE
  if(type=="effects") {
    raw <- field("path","mix_effect"); meta$effect_scale <- object$effect_scale; meta$component <- object$component
    notes <- tr("Link-scale contrasts and response-scale differences are distinct.","Contrastes na escala do preditor linear e diferen\u00e7as na escala da resposta s\u00e3o distintos."); semantic <- FALSE
  } else if(type %in% c("blending","importance","joint_importance","contrast")) {
    if(type=="blending") {require_fields(c("anchors","contrast","adjust")); raw <- field("table")}
    if(type %in% c("importance","joint_importance")) {require_fields(c("slope_contrast","joint_test","adjust")); raw <- field(if(type=="importance") "table" else "joint_test")}
    if(type=="contrast") {require_fields(c("contrast","rhs","unrestricted")); raw <- field("test")}
    meta$adjust <- object$adjust; meta$equivalence_margin <- object$equivalence_margin
    notes <- tr("Original contrasts and multiplicity adjustments retained; no automatic component elimination.","Contrastes e ajustes de multiplicidade originais preservados; sem elimina\u00e7\u00e3o autom\u00e1tica de componentes.")
  } else if(type=="trace_bootstrap") {
    raw <- field("table","mix_trace_bootstrap"); meta$band_scope <- object$band_scope; meta$band_status <- object$band_status; semantic <- FALSE
    notes <- tr("Pointwise intervals and simultaneous finite-grid bands are distinct; bands cover separate estimand families.","Intervalos pontuais e bandas simult\u00e2neas em malha finita s\u00e3o distintos; bandas abrangem fam\u00edlias separadas de estimandos.")
  } else if(type %in% c("bootstrap","variance_bootstrap","bootstrap_status","bootstrap_diagnostics","bootstrap_selection")) {
    if(!boot) .mix_stop("Supply a bootstrap result object.")
    if(type %in% c("bootstrap","variance_bootstrap")) {
      raw <- field("intervals")
      if(type=="variance_bootstrap") {
        if(!has("mix_mixed_bootstrap")) .mix_stop("Variance bootstrap requires mix_mixed_bootstrap.")
        raw <- raw[raw$estimand=="variance_covariance",,drop=FALSE]
      }
      meta$interval <- object$interval %||% "percentile"
      notes <- tr("Intervals are original marginal intervals; optimum intervals condition on finite feasible solutions. NA is not zero.","Intervalos marginais originais; intervalos do \u00f3timo condicionados a solu\u00e7\u00f5es vi\u00e1veis finitas. NA n\u00e3o significa zero.")
    } else if(type=="bootstrap_status") {
      raw <- field(if(has("mix_bootstrap")) "failures" else "status")
      notes <- if(has("mix_bootstrap")) tr("Only failed attempts are listed.","Somente tentativas com falha s\u00e3o listadas.") else tr("All attempted replicates, including failures and infeasibility.","Todas as r\u00e9plicas tentadas, inclusive falhas e inviabilidade.")
    } else if(type=="bootstrap_diagnostics") {
      if(has("mix_mixed_bootstrap")) raw <- field("diagnostics") else {
        counts <- c(object$successful,object$B-object$successful)
        metric <- c("accepted_refit","not_accepted")
        den <- rep(object$B,2L)
        if(!is.null(object$feasible)) {counts<-c(counts,object$feasible,object$feasible); metric<-c(metric,"feasible_given_attempted","feasible_given_refit"); den<-c(den,object$B,object$successful)}
        rate <- ifelse(den>0,counts/den,NA_real_)
        raw <- data.frame(metric=metric,count=counts,denominator=den,frequency=rate,mcse=sqrt(rate*(1-rate)/ifelse(den>0,den,NA_real_)))
      }
      notes <- tr("Denominators are explicit; Monte Carlo errors describe simulation precision, not confidence intervals for conformity.","Denominadores expl\u00edcitos; erros Monte Carlo descrevem precis\u00e3o da simula\u00e7\u00e3o, n\u00e3o intervalos de confian\u00e7a de conformidade.")
    } else {
      raw <- field("selection"); meta$attempted_denominator <- object$B; meta$conditional_denominator <- object$feasible; meta$candidates <- object$candidates
      notes <- tr("Selection frequencies use attempted and feasible-optimum denominators respectively.","Frequ\u00eancias de sele\u00e7\u00e3o usam, respectivamente, tentativas e \u00f3timos vi\u00e1veis como denominadores.")
    }
  } else if(type=="variance_components") {
    if(!has("mix_fit_mixed")) .mix_stop("Variance components require a mixed fit.")
    vc <- mix_variance_components(object); raw <- vc$components; meta$singular <- vc$singular; meta$convergence <- vc$convergence; meta$family <- vc$family
    notes <- tr("Variance/covariance and SD/correlation columns have different units; no Wald intervals for variance components.","Colunas de vari\u00e2ncia/covari\u00e2ncia e DP/correla\u00e7\u00e3o t\u00eam unidades distintas; sem intervalos de Wald para componentes de vari\u00e2ncia.")
  } else if(type=="optimum") {
    if(!has("mix_optimum")) .mix_stop("Supply a mix_optimum.")
    raw <- data.frame(component=names(object$composition),proportion=unname(object$composition))
    meta$prediction<-object$prediction; meta$prediction_interval<-c(lower=object$lower,upper=object$upper); meta$cost<-object$cost; meta$goal<-object$goal; meta$mixture_total<-object$spec$total; meta$global_certificate<-FALSE
    notes <- tr("Composition in original units; fitted response interval is not an interval for optimum location.","Composi\u00e7\u00e3o nas unidades originais; intervalo da resposta ajustada n\u00e3o \u00e9 intervalo da localiza\u00e7\u00e3o do \u00f3timo.")
  } else if(type=="optimum_summary") {
    if(!has("mix_optimum") && !has("mix_multiopt")) .mix_stop("Supply an optimization result.")
    if(has("mix_optimum")) {
      raw <- data.frame(metric=c("prediction","mean_interval_lower","mean_interval_upper","cost"),value=c(object$prediction,object$lower,object$upper,object$cost))
    } else {
      raw <- data.frame(metric=c("overall_desirability","cost"),value=c(object$overall,object$cost))
    }
    meta$composition <- object$composition; meta$global_certificate <- FALSE
    notes <- tr("Nominal optimum summary; mean intervals at a selected point are not selection-adjusted.","Resumo do \u00f3timo nominal; intervalos da m\u00e9dia no ponto selecionado n\u00e3o s\u00e3o ajustados pela sele\u00e7\u00e3o.")
  } else if(type=="optimum_interval") {
    raw <- field("intervals","mix_optimum_ci"); meta$response_interval<-object$response_interval
    notes <- tr("Marginal percentile intervals conditional on successful replicates.","Intervalos percentil marginais condicionados \u00e0s r\u00e9plicas bem-sucedidas.")
  } else if(type=="near_optimal") {
    raw <- field("near_optimal","mix_optimum"); meta$near_tolerance<-object$near_tolerance; semantic<-FALSE
    notes <- tr("Finite evaluated near-optimum support; no continuous-region certificate.","Suporte finito avaliado de solu\u00e7\u00f5es quase \u00f3timas; sem certifica\u00e7\u00e3o de regi\u00e3o cont\u00ednua.")
  } else if(type=="desirability") {
    if(!has("mix_multiopt")) .mix_stop("Supply a mix_multiopt.")
    raw <- data.frame(response=names(object$prediction),prediction=unname(object$prediction),desirability=unname(object$desirability[names(object$prediction)]),weight=unname(object$response_weights[names(object$prediction)]))
    meta$composition<-object$composition; meta$overall<-object$overall; meta$cost<-object$cost; meta$acceptable<-object$acceptable
    notes <- tr("Individual desirabilities and weights; global desirability, composition and cost are in metadata.","Desejabilidades individuais e pesos; desejabilidade global, composi\u00e7\u00e3o e custo nos metadados.")
  } else if(type %in% c("overlay","pareto","compromise","sensitivity")) {
    if(type=="overlay") raw<-field("overlay","mix_multiopt") else if(has("mix_multiopt") && type=="pareto") {
      if(isFALSE(object$search$pareto_computed)) .mix_stop("Pareto was not computed.")
      raw<-field("pareto")
    } else {
      require_fields(c("normalization","selected","epsilon_selected","global_certificate"))
      raw<-field(switch(type,pareto="pareto",compromise="candidates",sensitivity="sensitivity")); meta$selected<-object$selected; meta$epsilon_selected<-object$epsilon_selected; meta$weights<-object$weights
    }
    semantic<-FALSE; meta$global_certificate<-FALSE
    notes<-tr("Finite evaluated support; an empty table is not evidence of continuous infeasibility.","Suporte finito avaliado; tabela vazia n\u00e3o comprova inviabilidade cont\u00ednua.")
  } else if(type=="residual_covariance") {
    if(!has("mix_multi_bootstrap")) .mix_stop("Supply a joint bootstrap result.")
    V<-object$residual_covariance; raw<-data.frame(response=rownames(V) %||% colnames(V) %||% seq_len(nrow(V)),as.data.frame(V,check.names=FALSE),check.names=FALSE); semantic<-FALSE
    notes<-tr("Residual covariance on original response scales.","Covari\u00e2ncia residual nas escalas originais das respostas.")
  } else {
    raw<-field(switch(type,conformity="map",conformity_marginal="marginal",risk_selected="risk_selected",stability="map"),"mix_conformity")
    if(type=="stability") raw<-raw[,intersect(c("candidate_id",object$spec$components,"feasible_frequency","near_optimum_frequency","near_given_feasible_rep","pareto_frequency","pareto_given_feasible_rep","optimum_frequency"),names(raw)),drop=FALSE]
    meta<-c(meta,object$diagnostics); meta$level <- object$bootstrap$level; meta$method <- object$bootstrap$method; semantic<-FALSE
    notes<-tr("Mean bootstrap conformity and predictive conformity for new observations are distinct. Stability frequencies are not predictive probabilities. Risk selection uses point estimates on finite support.","Conformidade bootstrap da m\u00e9dia e conformidade preditiva de novas observa\u00e7\u00f5es s\u00e3o distintas. Frequ\u00eancias de estabilidade n\u00e3o s\u00e3o probabilidades preditivas. Sele\u00e7\u00e3o sob risco usa estimativas pontuais em suporte finito.")
  }
  titles <- c(effects="Efeitos direcionais",blending="Desvios de aditividade",importance="Import\u00e2ncia dos componentes",joint_importance="Teste conjunto de import\u00e2ncia",contrast="Hip\u00f3tese linear",trace_bootstrap="Trajet\u00f3rias bootstrap",bootstrap="Intervalos bootstrap",bootstrap_status="Estado das r\u00e9plicas",bootstrap_diagnostics="Diagn\u00f3sticos bootstrap",bootstrap_selection="Frequ\u00eancia de sele\u00e7\u00e3o",variance_components="Componentes de vari\u00e2ncia",variance_bootstrap="Incerteza dos componentes de vari\u00e2ncia",optimum="Composi\u00e7\u00e3o \u00f3tima",optimum_summary="Resumo do \u00f3timo",optimum_interval="Intervalos da composi\u00e7\u00e3o \u00f3tima",near_optimal="Solu\u00e7\u00f5es quase \u00f3timas",desirability="Desejabilidade individual",overlay="Viabilidade conjunta",pareto="Fronteira de Pareto",compromise="Solu\u00e7\u00f5es de compromisso",sensitivity="Sensibilidade aos pesos",conformity="Conformidade conjunta",conformity_marginal="Conformidade marginal",risk_selected="Sele\u00e7\u00e3o sob risco",stability="Estabilidade",residual_covariance="Covari\u00e2ncia residual")
  list(data=raw,notes=notes,metadata=meta,semantic=semantic,title=if(language=="pt") unname(titles[type]) else gsub("_"," ",type,fixed=TRUE))
}
