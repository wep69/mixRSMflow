# mixRSMflow 0.11.0.9001 \| 10A

## Objetivo e implementação

Atualização cumulativa do snapshot 09F (0.10.0.9006). A função
[`mix_table()`](https://wep69.github.io/mixRSMflow/reference/mix_table.md)
retorna uma lista de classe S3 `mix_table` com `data` (dados integrais),
`display` (texto formatado), `title`, `notes`, `units`, `type`,
`language`, `digits`, `p_digits` e `metadata`. Não refaz o ajuste nem
seleciona modelos. A formatação não altera os dados. Unidades são
rótulos, não conversões. Valores p menores que 10^(-p_digits), inclusive
zeros numéricos por subfluxo, são representados como menores que o
limiar; NA, NaN e Inf são distinguíveis com o token padrão. A formatação
em português utiliza vírgula decimal e traduz cabeçalhos e categorias
predefinidos, não nomes de componentes ou identificadores técnicos. Não
há letras de significância nem estrelas automáticas.

| Tipo | Origem |
|----|----|
| design | Dados do delineamento na ordem original |
| design_summary | Número de ensaios, composições distintas e identificadores estruturais |
| design_quality | mix_design_eval previamente calculado; critérios normalizados, não normalizados e eficiências |
| anova | mix_anova; decomposição gaussiana ou deviance residual do GLM |
| coefficients | Coeficientes e matriz de covariância; IC t pontual ou Wald normal assintótico |
| diagnostics | mix_diagnose; observações |
| diagnostic_summary | Resumo dos diagnósticos e avisos |
| comparison | mix_compare; ordenação opcional e rótulos associados ao identificador original |

A ANOVA explicita a decomposição do resíduo, evitando somar
indiscriminadamente todas as linhas, e registra se a SQ total é
centrada. Para GLM não é apresentada ANOVA gaussiana fictícia; o IC
normal de Wald é na escala do preditor linear. Para os critérios de
delineamento, G é avaliado em suporte finito; eficiências são razões e
não porcentagens. As comparações preservam as métricas e as verificações
de comparabilidade existentes; a identidade das unidades experimentais e
a adequação científica ainda requerem conferência. Não se excluem
observações automaticamente.

## Benchmarks

`tools/scientific_tables_benchmark_10A.py` executado com NumPy e SciPy:
26/26 verificações independentes. O exemplo de fios de Cornell (2002),
3ª ed., tabelas 2.4, 2.7 e 2.8, utiliza dados previamente transcritos e
presentes no snapshot de origem. Inclui SSE = 6,56, SST = 134,856, SSR =
128,296, F = 35,2031707317, p = 1,2023825376e-5, PRESS = 18,295, R² =
0,95135552 e R² ajustado = 0,92433081. O IC 95% do primeiro coeficiente
é \[10,334353; 13,065647\]. Foram também verificados exemplos sintéticos
de mínimos quadrados ponderados com offset e GLM Poisson (deviance
0,8116213824). Resultados completos:
`inst/metadata/scientific_tables_benchmark_10A.json`. São referências
matemáticas independentes, não execução das funções R.

## Validação e limitações

- Verificações estáticas de estrutura, API e Rd: PASS (3/3), com 77
  exports, 30 métodos S3, 269 definições, 28 vinhetas e 33 arquivos de
  testes. 2347 chamadas e 3146 argumentos nomeados inspecionados, sem
  inconsistências nos critérios dos verificadores.
- R/Rscript indisponível. Não há execução de testthat, renderização de
  vinhetas, R CMD build ou check. As auditorias não substituem o parser
  R.
- A 10A restringe inferência a `mix_fit` clássico (LM e GLM). Modelos
  mistos/GLS, efeitos, bootstrap, conformidade, otimização, tabelas de
  variância e exportação editorial serão tratados em 10B e 10C. Não se
  alterou
  [`mix_report()`](https://wep69.github.io/mixRSMflow/reference/mix_report.md)
  nem a API estatística preexistente nesta rodada.
- Tradução parcial de metadados e avisos técnicos. Não há validação de
  equivalência editorial com rsmFlow. Não foi executada diretamente a
  skill SCIENTIFIC_PACKAGE_BUILDER. Pendências das fases anteriores
  permanecem válidas.

## Validação local no Windows 11

Extrair o snapshot, instalar as dependências indicadas em DESCRIPTION,
abrir a pasta raiz do pacote no RStudio e executar:

``` r

# Na raiz do pacote
pkgload::load_all()
testthat::test_file("tests/testthat/test-scientific-tables-10A.R")
testthat::test_local()
source("inst/examples/scientific-tables-mixtures.R")
```

`pkgload` é uma dependência de desenvolvimento; instalar se necessário.
Conferir dados brutos e apresentação, incluindo NA e p pequeno, executar
a vinheta e `R CMD build` / `R CMD check --as-cran` conforme o protocolo
local. Não promover à versão estável se houver falhas.

## Próxima subfase

10B (0.11.0.9002): tabelas de efeitos, bootstrap, otimização, Pareto,
conformidade e componentes de variância; preservar denominadores,
escalas, tipos de intervalo e suporte avaliado.
