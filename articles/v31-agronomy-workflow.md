# Agronomia: delineamento, ajuste e otimização binária

## Pergunta científica

Qual composição de fibra de coco e composto orgânico maximiza a matéria
seca prevista? As observações são simuladas e representam unidades
experimentais independentes. O delineamento usa limites previamente
especificados; as repetições não são subamostras da mesma unidade.

## Análise

A comparação linear/quadrática considera ajuste, diagnóstico e
plausibilidade científica, não somente AIC ou valor p. O ótimo em malha
é um candidato, não certificado global. Os intervalos de confiança são
pontuais; a distribuição bootstrap do ótimo descreve a instabilidade da
seleção. B=50 serve exclusivamente à demonstração.

``` r

source(system.file("examples", "workflow-agronomy-11B.R", package="mixRSMflow"), local=TRUE)
```

``` r

comparison
```

    ##   id             model engine  n p       AIC       BIC      RMSE     PRESS
    ## 1  1    scheffe_linear     lm 21 2 32.493428 35.626995 0.4546885 5.5494827
    ## 2  2 scheffe_quadratic     lm 21 3 -8.515741 -4.337651 0.1632993 0.7796426
    ##   condition_number        R2 R2_adjusted R2_predicted  R2_type
    ## 1         2.170156 0.5373268   0.5129756    0.4086024 centered
    ## 2        16.274907 0.9403219   0.9336910    0.9169150 centered

``` r

mix_diagnose(f)
```

    ## <mix_diagnostics>
    ##  Rank: 3 / 3  Condition number: 16.275 
    ##  .row fitted      residual  leverage cooks_distance standardized_residual
    ##     1 7.5100 -2.000000e-01 0.2539683   1.955636e-01         -1.312785e+00
    ##     2 7.5100 -2.664535e-15 0.2539683   3.471131e-29         -1.748981e-14
    ##     3 7.5100  2.000000e-01 0.2539683   1.955636e-01          1.312785e+00
    ##     4 7.8775 -2.000000e-01 0.0952381   4.986150e-02         -1.192079e+00
    ##     5 7.8775  0.000000e+00 0.0952381   0.000000e+00          0.000000e+00
    ##     6 7.8775  2.000000e-01 0.0952381   4.986150e-02          1.192079e+00
    ##     7 8.0000 -2.000000e-01 0.0952381   4.986150e-02         -1.192079e+00
    ##     8 8.0000 -8.881784e-16 0.0952381   9.833446e-31         -5.293895e-15
    ##     9 8.0000  2.000000e-01 0.0952381   4.986150e-02          1.192079e+00
    ##    10 7.8775 -2.000000e-01 0.1111111   6.026786e-02         -1.202676e+00
    ##  studentized_deleted        dffits press_residual
    ##        -1.341641e+00 -7.827937e-01  -2.680851e-01
    ##        -1.699704e-14 -9.917092e-15  -3.571611e-15
    ##         1.341641e+00  7.827937e-01   2.680851e-01
    ##        -1.207122e+00 -3.916420e-01  -2.210526e-01
    ##         0.000000e+00  0.000000e+00   0.000000e+00
    ##         1.207122e+00  3.916420e-01   2.210526e-01
    ##        -1.207122e+00 -3.916420e-01  -2.210526e-01
    ##        -5.144741e-15 -1.669174e-15  -9.816709e-16
    ##         1.207122e+00  3.916420e-01   2.210526e-01
    ##        -1.218785e+00 -4.309056e-01  -2.250000e-01

``` r

opt$composition
```

    ##   coconut   compost 
    ## 0.3304878 0.6695122

``` r

bt$intervals
```

    ##               estimand            term estimate  std_error    lower     upper
    ## 1          coefficient         coconut 4.000000 0.21439291 3.567159  4.391811
    ## 2          coefficient         compost 7.000000 0.10639446 6.804702  7.200885
    ## 3          coefficient coconut:compost 9.000000 0.68629962 7.765498 10.613661
    ## 4      mean_prediction               1 7.510000 0.06858853 7.374531  7.640030
    ## 5      mean_prediction               2 7.580744 0.06434668 7.446755  7.701787
    ## 6      mean_prediction               3 7.645975 0.06085417 7.513640  7.758325
    ## 7      mean_prediction               4 7.705694 0.05809781 7.575187  7.809645
    ## 8      mean_prediction               5 7.759900 0.05604196 7.631395  7.855746
    ## 9      mean_prediction               6 7.808594 0.05462741 7.682265  7.899381
    ## 10     mean_prediction               7 7.851775 0.05377417 7.727796  7.948219
    ## 11     mean_prediction               8 7.889444 0.05338755 7.767989  7.988453
    ## 12     mean_prediction               9 7.921600 0.05336601 7.802844  8.024573
    ## 13     mean_prediction              10 7.948244 0.05360868 7.832360  8.054596
    ## 14     mean_prediction              11 7.969375 0.05402128 7.856537  8.078523
    ## 15     mean_prediction              12 7.984994 0.05451974 7.875376  8.096475
    ## 16     mean_prediction              13 7.995100 0.05503191 7.887324  8.109439
    ## 17     mean_prediction              14 7.999694 0.05549770 7.893491  8.116279
    ## 18     mean_prediction              15 7.998775 0.05586844 7.894519  8.117449
    ## 19     mean_prediction              16 7.992344 0.05610582 7.890409  8.112912
    ## 20     mean_prediction              17 7.980400 0.05618085 7.881161  8.102095
    ## 21     mean_prediction              18 7.962944 0.05607286 7.866216  8.084999
    ## 22     mean_prediction              19 7.939975 0.05576887 7.844224  8.061622
    ## 23     mean_prediction              20 7.911494 0.05526321 7.817455  8.031966
    ## 24     mean_prediction              21 7.877500 0.05455751 7.786699  7.996030
    ## 25     mean_prediction              22 7.837994 0.05366113 7.750830  7.953814
    ## 26     mean_prediction              23 7.792975 0.05259201 7.708847  7.906347
    ## 27     mean_prediction              24 7.742444 0.05137800 7.660842  7.852949
    ## 28     mean_prediction              25 7.686400 0.05005884 7.608313  7.794913
    ## 29     mean_prediction              26 7.624844 0.04868857 7.552560  7.734324
    ## 30     mean_prediction              27 7.557775 0.04733835 7.491230  7.667952
    ## 31     mean_prediction              28 7.485194 0.04609909 7.424199  7.595797
    ## 32     mean_prediction              29 7.407100 0.04508293 7.347872  7.511556
    ## 33     mean_prediction              30 7.323494 0.04442167 7.259978  7.418404
    ## 34     mean_prediction              31 7.234375 0.04426015 7.165094  7.319562
    ## 35     mean_prediction              32 7.139744 0.04474318 7.062883  7.217576
    ## 36     mean_prediction              33 7.039600 0.04599753 6.959254  7.122739
    ## 37     mean_prediction              34 6.933944 0.04811439 6.848947  7.024596
    ## 38     mean_prediction              35 6.822775 0.05113952 6.728051  6.923070
    ## 39     mean_prediction              36 6.706094 0.05507483 6.601106  6.820533
    ## 40     mean_prediction              37 6.583900 0.05988911 6.472642  6.713929
    ## 41     mean_prediction              38 6.456194 0.06553222 6.338518  6.590214
    ## 42     mean_prediction              39 6.322975 0.07194726 6.196543  6.459878
    ## 43     mean_prediction              40 6.184244 0.07907877 6.048357  6.327660
    ## 44     mean_prediction              41 6.040000 0.08687690 5.892283  6.191927
    ## 45 optimum_composition         coconut 0.327500 0.01111868 0.310000  0.345000
    ## 46 optimum_composition         compost 0.672500 0.01111868 0.655000  0.690000
    ## 47    optimum_response        dry_mass 7.999694 0.05582923 7.895528  8.117449
    ##    status
    ## 1      ok
    ## 2      ok
    ## 3      ok
    ## 4      ok
    ## 5      ok
    ## 6      ok
    ## 7      ok
    ## 8      ok
    ## 9      ok
    ## 10     ok
    ## 11     ok
    ## 12     ok
    ## 13     ok
    ## 14     ok
    ## 15     ok
    ## 16     ok
    ## 17     ok
    ## 18     ok
    ## 19     ok
    ## 20     ok
    ## 21     ok
    ## 22     ok
    ## 23     ok
    ## 24     ok
    ## 25     ok
    ## 26     ok
    ## 27     ok
    ## 28     ok
    ## 29     ok
    ## 30     ok
    ## 31     ok
    ## 32     ok
    ## 33     ok
    ## 34     ok
    ## 35     ok
    ## 36     ok
    ## 37     ok
    ## 38     ok
    ## 39     ok
    ## 40     ok
    ## 41     ok
    ## 42     ok
    ## 43     ok
    ## 44     ok
    ## 45     ok
    ## 46     ok
    ## 47     ok

``` r

p
```

![](v31-agronomy-workflow_files/figure-html/unnamed-chunk-2-1.png)

``` r

mix_plot(bt,"binary_optimum_density",distribution="ecdf")
```

![](v31-agronomy-workflow_files/figure-html/unnamed-chunk-2-2.png)

## Exportação e reprodutibilidade

As tabelas preservam os dados integrais em `data`, e a apresentação em
`display`. A exportação não reajusta o modelo. Registre a versão do
pacote, as sementes, os limites e os diagnósticos. Use arquivos
temporários para testar o fluxo.

``` r

mix_export_bundle(tabs, tempdir(), plots=list(p), table_format="html")
utils::sessionInfo()
```

## English summary

The simulated binary substrate experiment illustrates restricted design,
model comparison, diagnostics, pointwise confidence bands, finite-grid
optimization and bootstrap uncertainty. For real experiments,
independently randomize units and increase B after checking Monte Carlo
stability.
