# Scientific tables: designs and classical mixture inference

[`mix_table()`](https://wep69.github.io/mixRSMflow/reference/mix_table.md)
separates numeric data from presentation. Use `data` for calculations,
not the formatted `display`. Units are labels, not conversions. The
function does not refit models or select a model automatically.

``` r

library(mixRSMflow)
sp <- mix_spec(c("A","B","C"))
d <- mix_design(sp,"simplex_lattice",degree=3,randomize=FALSE)
dat <- d$data[rep(seq_len(nrow(d$data)),each=2),,drop=FALSE]
dat$y <- with(dat,2*A+3*B+5*C+4*A*B)+rep(c(-.1,.1),nrow(d$data))
f <- mix_fit("y",dat,sp)
g <- mix_fit("y",dat,sp,"scheffe_linear")
mix_table(d,"design_summary",language="pt")
```

    ## Resumo do delineamento 
    ## 
    ##              Indicador   Valor
    ##                Ensaios 10,0000
    ##  Composições distintas 10,0000
    ##            Componentes  3,0000
    ##       Total da mistura  1,0000
    ## 
    ## A ordem dos ensaios e as unidades originais da composição são preservadas. Composições distintas não são necessariamente unidades experimentais independentes.

``` r

mix_table(mix_design_eval(d,evaluation=d$data))
```

    ## Design quality 
    ## 
    ##     metric    value unscaled absolute_efficiency
    ##          D   0.0352   0.3523                  NA
    ##          A 547.2857  54.7286                  NA
    ##          I   6.0000   0.6000                  NA
    ##          G   8.8571   0.8857              0.6774
    ##          E   0.0042   0.0420                  NA
    ##  condition  81.5444       NA                  NA
    ## 
    ## D, A, I, G and E use normalized information M = X'X/n; G uses finite evaluation support.
    ## Efficiencies are ratios, not percentages; unavailable measures remain NA.

``` r

a <- mix_table(f,"anova",language="pt",digits=3)
a
```

    ## ANOVA / deviance residual 
    ## 
    ##            Fonte GL     SQ    QM       F  Valor p
    ##        Regressão  5 12,198 2,440 170,765 < 0,0001
    ##          Resíduo 14  0,200 0,014      NA       NA
    ##  Falta de ajuste  4  0,000 0,000   0,000   1,0000
    ##        Erro puro 10  0,200 0,020      NA       NA
    ##            Total 19 12,398    NA      NA       NA
    ## 
    ## O resíduo é decomposto em falta de ajuste e erro puro; não somar todas as linhas.
    ## Soma de quadrados total: centrada
    ## Os testes F pressupõem o modelo gaussiano independente ajustado; testes indefinidos permanecem NA.
    ## Valores p muito pequenos, inclusive zeros numéricos por subfluxo, são exibidos abaixo do limiar de apresentação; os valores originais são preservados.

``` r

str(a$data)
```

    ## 'data.frame':    5 obs. of  6 variables:
    ##  $ source : chr  "Regression" "Residual" "Lack of fit" "Pure error" ...
    ##  $ df     : int  5 14 4 10 19
    ##  $ SS     : num  12.2 0.2 0 0.2 12.4
    ##  $ MS     : num  2.4395 0.0143 0 0.02 NA
    ##  $ F      : num  171 NA 0 NA NA
    ##  $ p_value: num  4.96e-12 NA 1.00 NA NA
    ##  - attr(*, "total_type")= chr "centered"

``` r

mix_table(f,"coefficients",level=.95,language="pt")
```

    ## Coeficientes do modelo 
    ## 
    ##  Termo Estimativa Erro padrão Estatística GL  Valor p IC inferior IC superior
    ##      A     2,0000      0,0795     25,1447 14 < 0,0001      1,8294      2,1706
    ##      B     3,0000      0,0795     37,7171 14 < 0,0001      2,8294      3,1706
    ##      C     5,0000      0,0795     62,8619 14 < 0,0001      4,8294      5,1706
    ##    A:B     4,0000      0,3521     11,3602 14 < 0,0001      3,2448      4,7552
    ##    A:C 2,0896e-15      0,3521  5,9344e-15 14   1,0000     -0,7552      0,7552
    ##    B:C 1,5426e-15      0,3521  4,3809e-15 14   1,0000     -0,7552      0,7552
    ## 
    ## Intervalos t pontuais; coeficientes na base ajustada e na escala original da composição.
    ## Valores p muito pequenos, inclusive zeros numéricos por subfluxo, são exibidos abaixo do limiar de apresentação; os valores originais são preservados.

``` r

mix_table(f,"diagnostic_summary")
```

    ## Diagnostic summary 
    ## 
    ##              metric   value
    ##                   n 20.0000
    ##                   p  6.0000
    ##                rank  6.0000
    ##    condition_number  9.0302
    ##        max_leverage  0.4429
    ##  max_cooks_distance  0.1664
    ## 
    ## Rows refer to the fitted-data order; residual definitions follow mix_diagnose. Diagnostics do not automatically exclude observations.

``` r

mix_table(list(linear=g,quadratic=f),criterion="PRESS")
```

    ## Model comparison 
    ## 
    ##  id             model engine  n p      AIC      BIC   RMSE  PRESS
    ##   2 scheffe_quadratic     lm 20 6 -21.3459 -14.3757 0.1000 0.4361
    ##   1    scheffe_linear     lm 20 3  20.0197  24.0027 0.3268 3.0816
    ##  condition_number     R2 R2_adjusted R2_predicted  R2_type     label
    ##            9.0302 0.9839      0.9781       0.9648 centered quadratic
    ##            1.4142 0.8277      0.8075       0.7514 centered    linear
    ## 
    ## AIC/BIC and PRESS have model-specific availability; missing values are not zero.
    ## RMSE is unweighted; PRESS and R-squared use fit weights for Gaussian models. R-squared definitions must agree for comparison.

The Gaussian ANOVA residual includes lack of fit and pure error, so rows
are not all additive. Coefficient intervals are pointwise; GLM inference
uses asymptotic normal Wald intervals on the link scale. A GLM ANOVA
request displays residual deviance only. Design quality uses previously
evaluated support, and its efficiencies are ratios. Diagnostic flags do
not justify automatic exclusion. Comparisons use the upstream
comparability checks; the researcher must still establish identical
experimental units, data order and scientific suitability. Structured
model tables and export are subsequent work.
