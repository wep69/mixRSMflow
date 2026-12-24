# mixRSMflow 0.11.0.9002 \| Subfase 10B

## Escopo

Atualização cumulativa do snapshot 10A, sem modificar os algoritmos de
ajuste, reamostragem ou otimização. A função
[`mix_table()`](https://wep69.github.io/mixRSMflow/reference/mix_table.md)
admite 25 tipos adicionais de tabela. Os resultados sem classe formal
exigem indicação explícita de `type`. Os dados originais ficam em
`data`; `display` contém texto formatado. As tabelas de candidatos
preservam os nomes das colunas, que podem incluir nomes de componentes
ou respostas definidos pelo usuário.

## Módulos

- Efeitos: effects, blending, importance, joint_importance, contrast,
  trace_bootstrap.
- Bootstrap: bootstrap, bootstrap_status, bootstrap_diagnostics,
  bootstrap_selection, variance_bootstrap, residual_covariance.
- Modelos estruturados: coefficients (GLS e mistos),
  variance_components.
- Otimização: optimum, optimum_summary, optimum_interval, near_optimal,
  desirability, overlay, pareto, compromise, sensitivity.
- Conformidade: conformity, conformity_marginal, risk_selected,
  stability.

## Decisões metodológicas

Intervalos já armazenados não são recalculados; nível e método originais
são preservados quando disponíveis. Inferência GLS t aproximada com n-p
graus de liberdade e covariância ajustada; modelos mistos usam Wald
normal assintótico, sem graus de liberdade aproximados de Satterthwaite
ou Kenward-Roger. Não são calculados intervalos de Wald para componentes
de variância. Frequências de seleção, viabilidade e conformidade não são
intercambiáveis; denominadores explícitos e erros Monte Carlo são
apresentados quando disponíveis. O Pareto não calculado gera erro
informativo. Nenhuma certificação de ótimo global é inferida. Sem letras
de significância automáticas. Tradução parcial; identificadores
originais das respostas e componentes são preservados. Não houve nova
consulta ao livro de Cornell; esta etapa apresenta resultados de métodos
previamente implementados. As skills científicas específicas não foram
executadas diretamente.

## Evidência

`tools/decision_tables_benchmark_10B.py`: 21/21 verificações de
referência independentes em Python, incluindo GLS com covariância
conhecida, intervalos, denominadores, desejabilidade ponderada, custo,
Pareto e conformidade. Não equivale a teste da API R ou ajuste REML.
Três verificadores estáticos passaram. Testes testthat adicionados, NÃO
EXECUTADOS: ambiente sem R/Rscript. Exemplo simulado para Agronomia,
Ciência dos Alimentos e Química Industrial; vinheta v29 não renderizada.
Nenhuma dependência obrigatória nova.

## Validação local (Windows 11)

Em R, na pasta que contém a raiz extraída mixRSMflow, instalar
dependências conforme DESCRIPTION, inclusive testthat e as opcionais
nlme/lme4 para testes estruturados. Executar:

``` r

install.packages(c("pkgload", "testthat", "nlme", "lme4"))
pkgload::load_all("mixRSMflow")
testthat::test_file("mixRSMflow/tests/testthat/test-decision-tables-10B.R")
testthat::test_dir("mixRSMflow/tests/testthat")
```

Em terminal com R e Rtools compatíveis no PATH:

``` powershell
R CMD build mixRSMflow
R CMD check --as-cran mixRSMflow_0.11.0.9002.tar.gz
```

Conferir vinheta v29, notas e tabelas, inclusive objetos vazios e
modelos singulares. Não promover versão sem resultados de execução.
Exportação Word, Excel, LaTeX e HTML permanece para 10C. Compatibilidade
editorial com rsmFlow ainda não certificada. Pendências anteriores,
incluindo benchmark 09C, não foram encerradas nesta rodada.
