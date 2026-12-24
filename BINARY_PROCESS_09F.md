# mixRSMflow 0.10.0.9006 \| Subfase 09F

## Escopo e decisões

Atualização cumulativa de 0.10.0.9005. Implementação de uma malha
cartesiana entre o segmento viável de composição e uma variável numérica
de processo, sem renormalizar a composição. Os outros fatores são
fixados em valores explicitados, medianas observadas ou configurações
armazenadas da otimização. São exigidos limites marginais comuns de
processo entre os modelos; isso não assegura suporte experimental
conjunto, nem incorpora restrições conjuntas composição-processo. Não se
afirma nova reprodução de dados de Cornell nesta etapa. Trata-se de
extensão gráfica dos modelos mistura-processo, mistura-quantidade e
multirresposta já rastreados no pacote.

## API e visualizações

[`mix_binary_process_data()`](https://wep69.github.io/mixRSMflow/reference/mix_binary_process_data.md)
devolve `grid`, `newdata`, `path`, `process`, `process_levels`,
`process_values`, `quantity`, `level`, `observed`, `predictions`,
`desirabilities`, `pass`, `amount` e `response`. O primeiro componente
variável é o padrão; admite segmento efetivo em misturas com mais
componentes. O máximo é 301 x 301 nós; singularidades geométricas e
variáveis não numéricas são rejeitadas.

- `binary_process_contour`: mapa de resposta e isolinhas em malha
  regular; níveis irregulares são apresentados por pontos.
- `binary_process_surface`: superfície 3D com persp ou Plotly.
- `binary_process_wireframe`: malha 3D com persp ou linhas separadas
  Plotly.
- `binary_process_profiles`: curvas de resposta para níveis de processo
  (cinco níveis por padrão), com observações coincidentes.
- `binary_amount_surface`: superfície específica do modelo de quantidade
  total positiva.
- `binary_process_overlay`: pontos de atendimento nominal a limites e
  orçamento, sem interpolação.
- `binary_process_desirability`: desejabilidade nominal global, com
  critérios da otimização armazenada.
- `binary_process_uncertainty`: EP ou variância da média na escala do
  preditor linear.

Os mapas multirresposta avaliam novas composições e níveis de processo
utilizando os modelos existentes; não refazem ajustes nem certificam um
novo ótimo. Quando a quantidade varia, o custo usa o valor por nó, C = a
\* sum(c_i\*x_i)/T. A viabilidade é determinística para as predições
nominais, não uma probabilidade preditiva. O EP da média não inclui
variância residual de nova observação. Não há novo bootstrap.

Shiny: seleção de um fator numérico ou quantidade, ordem polinomial,
gráficos binários fundamentais, otimização nominal individual, gráficos
mistura-processo, idioma, resolução, download PDF e visualização Plotly
opcional. A API ainda é necessária para múltiplos fatores fixos,
especificações multirresposta, bootstrap e Pareto.
`run_mixrsm_app(launch=FALSE)` retorna um objeto de aplicação para
testes sem servidor. As limitações herdadas do editor de restrições não
foram resolvidas nesta etapa.

## Evidência

`tools/binary_process_benchmark_09F.py` executado com NumPy/SciPy: 30/30
verificações independentes PASS. Experimento simulado com 42
observações, posto 6, 36 graus de liberdade residuais, 65 pontos de
avaliação. Em A=0,4 e processo=2, resposta 6,84; EP 0,02545875; IC95%
\[6,78836725; 6,89163275\]. No cenário de quantidade, custo 3,60. 50/65
pontos satisfazem as duas restrições nominais. Essas referências não são
execução da implementação R. Resultados detalhados no JSON
correspondente em inst/metadata. Verificadores estáticos 3/3 PASS;
delimitadores, chamadas textuais, documentação, exportações e
dependências, sem equivalência a um parser R.

## Validação local (Windows 11)

Descompactar ZIP em pasta local, abrir R/RStudio com diretório de
trabalho na raiz mixRSMflow e instalar dependências necessárias.
Executar:

``` r

# Executar na raiz do pacote, em uma sessão limpa
# install.packages(c("pkgload", "testthat", "ggplot2", "shiny", "plotly", "htmlwidgets", "knitr", "rmarkdown", "roxygen2", "rcmdcheck"))
pkgload::load_all(".")
testthat::test_file("tests/testthat/test-binary-process-09F.R")
testthat::test_local(".")
source("inst/examples/binary-process-mixtures.R")
print(results$food_science$contour)
mix_plot(results$industrial_chemistry$fit, "binary_process_surface", engine="base", views=1, file="surface-09F.pdf")
mix_plot(results$industrial_chemistry$fit, "binary_process_wireframe", engine="plotly", file="wireframe-09F.html")
run_mixrsm_app()
```

Para verificar Shiny, importar CSV de um exemplo binário, especificar
componentes e limites, selecionar resposta e processo, ajustar, abrir
Static Graphics e Interactive Graphics, conferir eixo de composição,
valores, escalas, orientação e download. Para reproduzir o benchmark,
executar `python tools/binary_process_benchmark_09F.py` com numpy/scipy
instalados. Depois regenerar documentação com roxygen2, executar
vinhetas e `R CMD build`/`R CMD check --as-cran` ou rcmdcheck. Não
promover a versão antes de resolver falhas e revisar visualmente PDF,
SVG, TIFF e HTML. As versões anteriores e o benchmark 09C (18/19) ainda
exigem investigação. Não há R/Rscript neste ambiente, portanto nenhuma
execução de teste R, renderização, Shiny ou check foi realizada. As
skills científicas específicas não estão disponíveis para execução
direta; o trabalho foi feito pelas ferramentas locais, não por agentes
independentes.

## Próxima fase

10A: padronização de tabelas de delineamento, ANOVA, coeficientes,
diagnósticos e comparação de modelos, com preservação da precisão
numérica. A fase 09 encerra a implementação planejada, não a
certificação.
