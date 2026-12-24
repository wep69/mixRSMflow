# Ciência dos Alimentos: formulação ternária multirresposta

## Pergunta científica

Como conciliar textura e atividade de água de uma mistura de farinhas?
Os valores são simulados, e limites e custos são exclusivamente
didáticos. Os erros das duas respostas são gerados conjuntamente; a
análise preserva a unidade experimental comum.

## Análise

Diferencie as especificações obrigatórias da desejabilidade. Compare
custo, Pareto e compromisso, e depois verifique a conformidade de
futuras observações. Uma solução não selecionada por risco não significa
que a formulação seja impossível: a decisão está condicionada ao modelo
e à malha. B=50 não é suficiente para uma decisão industrial.

``` r

source(system.file("examples", "workflow-food-11B.R", package="mixRSMflow"), local=TRUE)
```

``` r

op$composition
```

    ## wheat  rice   oat 
    ##  0.05  0.90  0.05

``` r

cp$selected
```

    ## $loss
    ## [1] 24
    ## 
    ## $ideal_distance
    ## [1] 29
    ## 
    ## $topsis
    ## [1] 32

``` r

conf$diagnostics
```

    ## $B
    ## [1] 50
    ## 
    ## $evaluated
    ## [1] 50
    ## 
    ## $failed
    ## [1] 0
    ## 
    ## $feasible_replicates
    ## [1] 50
    ## 
    ## $half_evaluated
    ## [1] 25
    ## 
    ## $type
    ## [1] "future"
    ## 
    ## $predictive_seed
    ## [1] 104831
    ## 
    ## $min_probability
    ## [1] 0.9
    ## 
    ## $near_tol
    ## [1] 0.01
    ## 
    ## $pareto
    ## [1] TRUE
    ## 
    ## $include_cost
    ## [1] TRUE
    ## 
    ## $exact_specification_bounds
    ## [1] TRUE
    ## 
    ## $global_certificate
    ## [1] FALSE

``` r

conf$risk_selected
```

    ##      candidate_id wheat rice  oat mean_probability mean_mcse future_probability
    ## X.23           24  0.05  0.9 0.05                1         0                  1
    ##      future_mcse mean_probability_half future_probability_half
    ## X.23           0                     1                       1
    ##      feasible_frequency near_optimum_frequency near_given_feasible_rep
    ## X.23                  1                      1                       1
    ##      pareto_frequency pareto_given_feasible_rep optimum_frequency
    ## X.23                1                         1                 1
    ##      nominal_desirability cost risk_pass
    ## X.23            0.9264189 3.85      TRUE

``` r

p
```

![](v32-food-workflow_files/figure-html/unnamed-chunk-2-1.png)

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

This simulated three-flour study compares nominal desirability, costs,
Pareto compromises and joint predictive conformity. A finite support and
small illustrative bootstrap do not certify a continuous optimum or
product specifications.
