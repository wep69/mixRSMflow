# Química Industrial: misturas binárias, processo e quantidade

## Pergunta científica

Como a composição e a temperatura afetam a adesão prevista, e qual
composição minimiza custo em temperatura fixa? A escala de temperatura é
codificada, as respostas são simuladas e os custos não representam
preços de mercado.

## Análise

A composição soma um; temperatura não é um componente. A superfície
varia dois eixos independentes. O ótimo econômico fixa a temperatura em
2 e impõe a resposta média prevista mínima de 4. O estudo de quantidade
é separado: a quantidade total é positiva e varia em outro experimento.
Não interprete estes valores como formulações industriais recomendadas.

``` r

source(system.file("examples", "workflow-industrial-11B.R", package="mixRSMflow"), local=TRUE)
```

``` r

opt$composition
```

    ##       resin plasticizer 
    ##         0.2         0.8

``` r

opt$cost
```

    ## [1] 1.6

``` r

p
```

![](v33-industrial-workflow_files/figure-html/unnamed-chunk-2-1.png)

``` r

profiles
```

![](v33-industrial-workflow_files/figure-html/unnamed-chunk-2-2.png)

``` r

coef(fa)
```

    ##                         resin                   plasticizer 
    ##                  4.671707e-16                  1.545461e-15 
    ##             resin:plasticizer                   proc:amount 
    ##                  1.000000e+00                  2.000000e+00 
    ##             resin*proc:amount resin:plasticizer*proc:amount 
    ##                  1.000000e+00                 -1.834037e-15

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

The simulated coating workflow distinguishes process from mixture
amount, uses a constrained economic optimum at a fixed process setting,
and illustrates contours and profiles. Real process conditions require
engineering and safety validation.
