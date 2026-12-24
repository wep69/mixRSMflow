# mixRSMflow 0.12.0.9002 \| Subfase 11B

## Objetivo

Consolidar exemplos, vinhetas e testes públicos, sem modificar os
algoritmos estatísticos da versão 11A. Todos os exemplos novos são
simulados e as especificações de desempenho e custos são didáticas.

## Resultados

- 24 páginas Rd receberam blocos de exemplos, sincronizados com os
  comentários roxygen2 correspondentes.
- Cinco funções antes ausentes das chamadas nas vinhetas agora têm
  exemplos nos tutoriais v02, v04 e v20: geometria de faces,
  transformação simétrica, coeficientes de Cox, hipóteses lineares e
  componentes de variância.
- Onze funções antes sem chamadas diretas nos testes agora são
  contempladas por `test-documentation-11B.R`, incluindo as rotinas de
  auditoria, momentos, blocos, rotatabilidade, PCA, segmentação, tema e
  adaptadores opcionais.
- Três fluxos completos de Agronomia (binário), Ciência dos Alimentos
  (ternário multirresposta) e Química Industrial (binário com processo e
  estudo separado de quantidade). Scripts instaláveis em
  `inst/examples/workflow-*-11B.R`; vinhetas v31–v33 em português com
  sínteses em inglês.
- As 30 vinhetas anteriores foram inventariadas quanto a cabeçalhos e
  blocos de código; três receberam conteúdo complementar. Não se afirma
  revisão semântica exaustiva ou execução de todas as vinhetas.
- 33 vinhetas, 54 blocos R, 8 com eval=FALSE explícito. As 80 funções
  públicas possuem exemplos na ajuda, chamadas textuais nas vinhetas e
  nos testes. Isso não mede cobertura de execução.
- As linhas não vazias e não comentadas dos 42 arquivos R são idênticas
  às do snapshot 11A.

## Auditoria

4/4 verificadores estáticos aprovados. 2623 chamadas e 3348 argumentos
nomeados inspecionados; nenhuma incompatibilidade detectada. 36 arquivos
de testes. Não houve novos benchmarks estatísticos independentes nesta
rodada. R/Rscript indisponível; nenhuma execução R, compilação Stan,
renderização ou R CMD check é alegada.

## Validação local (Windows 11)

Descompactar o TAR.GZ, abrir o diretório raiz do pacote e instalar as
dependências declaradas em DESCRIPTION. Em R, na raiz:

``` r

# Regenerar documentação apenas numa cópia de desenvolvimento e conferir o diff.
roxygen2::roxygenise()
# Rodar os testes; conferir skips, falhas e warnings.
devtools::test()
# Stan: apenas com brms e toolchain configurados; smoke test, não diagnóstico posterior.
Sys.setenv(MIXRSMFLOW_TEST_STAN = "true")
testthat::test_file("tests/testthat/test-documentation-11B.R")
Sys.unsetenv("MIXRSMFLOW_TEST_STAN")
# Renderizar e instalar as vinhetas com suas dependências.
devtools::build(vignettes = TRUE)
devtools::check()
```

Após instalar a versão atual com vinhetas, testar os scripts instalados
por
`source(system.file("examples", "workflow-agronomy-11B.R", package="mixRSMflow"))`
e analogamente para os dois outros. Conferir resultados, limites,
figuras e tabelas; usar B maior em análises definitivas e avaliar erro
Monte Carlo. Confirmar o comportamento dos adaptadores opcionais. Todos
os gates anteriores permanecem abertos, inclusive divergências de
Cornell, direitos dos dados derivados, compatibilidade rsmFlow, testes
gráficos, cobertura frequentista e execução em Windows. A auditoria
textual não fecha o gate G12 de execução e regeneração da documentação.

## Próxima subfase 11C

Cheatsheets, infográficos, materiais didáticos e consolidação dos
benchmarks, com separação entre material pedagógico e evidência
executada.
