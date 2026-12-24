# mixRSMflow 0.13.0.9001 \| Subfase 12A

Data: 2026-12-11. Base: snapshot 0.12.0.9003 (11C).

## Implementação

Foi acrescentado `tests/testthat/test-integration-12A.R`, com quatro
blocos de integração: (1) delineamento e ajuste binário, predição,
intervalos e ótimo com total 1 ou 100; (2) tabelas em dois idiomas,
relatório HTML e preservação dos objetos no RDS do bundle; (3)
conformidade multirresposta, identidade dos candidatos, denominadores e
gráficos; (4) malha mistura-processo e perfis com processo fixado. Os
dados são simulados, com resposta conhecida. Não houve alteração nos
métodos estatísticos, nas 33 vinhetas ou nos materiais didáticos da 11C.

A função quadrática usada no primeiro cenário é y = 2 + 8x - 6x². Seu
máximo em \[0,1\] é 14/3, em x = 2/3. Esses são alvos analíticos para os
testes escritos, não resultados obtidos pelo pacote nesta etapa.

## Evidência estática

- 80 funções públicas, 30 métodos S3, 291 definições.
- 37 arquivos de teste, 143 blocos test_that, 700 locais de chamada
  direta de funções públicas, 80/80 funções representadas (comentários e
  strings removidos). Chamadas em funções auxiliares também contam; não
  se trata de cobertura executada.
- 17 funções públicas chamadas nos quatro novos blocos e sua função
  auxiliar.
- Sete arquivos com checagens explícitas de dependências opcionais; dois
  com flags de ambiente. Inventário lexical por arquivo, não grafo
  exaustivo.
- 5/5 auditorias estáticas aprovadas: estrutural, API, Rd, documentação
  e integração. 2.654 chamadas e 3.388 argumentos nomeados no auditor da
  API. Os métodos de contagem são diferentes entre os dois inventários.
- Nenhum teste R, benchmark numérico adicional, build, renderização ou R
  CMD check foi executado. R/Rscript não estão disponíveis no ambiente.

Arquivos: `inst/metadata/test_coverage_12A.csv`,
`test_file_inventory_12A.csv`, `validation_profiles_12A.csv`,
`tools/integration_audit_12A.py`, `STATIC_INTEGRATION_AUDIT_12A.json`.

## Execução local futura (ainda não realizada)

Em uma cópia descompactada, com dependências previamente instaladas:

``` r

stopifnot(file.exists("DESCRIPTION"))
devtools::test(filter = "integration-12A", reporter = "summary", stop_on_failure = TRUE)
devtools::test(reporter = "summary", stop_on_failure = TRUE)
# Ativar PSOCK apenas no ambiente preparado:
Sys.setenv(MIXRSMFLOW_TEST_PSOCK = "true")
devtools::test(filter = "mixed-bootstrap-08B", reporter = "summary", stop_on_failure = TRUE)
# Stan é opcional e exige toolchain configurada; não é certificação de convergência.
# Sys.setenv(MIXRSMFLOW_TEST_STAN = "true")
# devtools::test(filter = "documentation-11B", reporter = "summary", stop_on_failure = TRUE)
```

Registrar falhas, avisos, testes omitidos, versão do R, dependências e
sessionInfo(). Não interpretar skip como aprovação. O validador completo
será revisado na 12C. Os gates da 11A continuam abertos; a fase 12B
revisará divergências numéricas e casos extremos. O script legado
`inst/scripts/validate_local.R` ainda exige revisão do fluxo de execução
e restauração do ambiente antes da promoção. Não publicar a versão 1.0.0
com base apenas nas auditorias estáticas. Skills científicas específicas
não executadas diretamente.
