# mixRSMflow 0.10.0.9004 \| Subfase 09D

## Escopo e implementação

Atualização cumulativa do snapshot 09C. A nova função
[`mix_binary_data()`](https://wep69.github.io/mixRSMflow/reference/mix_binary_data.md)
fornece coordenadas originais, extremos viáveis, predições, erros
padrão, contrastes e observações. A API
[`mix_plot()`](https://wep69.github.io/mixRSMflow/reference/mix_plot.md)
incorpora dez tipos: `binary_design`, `binary_response`,
`binary_confidence`, `binary_prediction`, `binary_blending`,
`binary_comparison`, `binary_mean_se`, `binary_variance`,
`binary_residuals` e `binary_effect`.

- A geometria utiliza os vértices do poliedro e verifica a colinearidade
  e viabilidade de todos os nós. Inclui segmentos com componentes
  fixados ou igualdades lineares, e regiões de um único ponto. Rejeita
  polígonos genuinamente bidimensionais. Não renormaliza as proporções.
  O eixo complementar usa o total disponível para os dois componentes
  variáveis e é omitido se houver mais de dois. O delineamento mantém as
  repetições por tamanho do ponto, sem deslocar artificialmente as
  proporções.
- Curvas condicionadas aos níveis de processo e offset. Pontos
  observados sobrepostos somente se coincidirem com esses níveis;
  resíduos representam todas as observações. Comparações exigem os
  mesmos dados, resposta, especificação, processo, pesos, offset e
  família/link.
- Intervalos pontuais para a média e para uma observação futura
  independente. Predição disponível somente para Gaussianos identidade
  com pesos unitários. EP e variância correspondem à escala do preditor
  linear. Contrastes Gaussianos utilizam a matriz de covariância
  completa dos coeficientes. O desvio da reta entre extremos viáveis não
  implica automaticamente sinergismo benéfico; extremos restritos não
  são necessariamente ingredientes puros. O efeito de substituição é uma
  diferença em relação a uma referência, não uma derivada.
- A seleção automática agora usa curva de resposta ou segmento de
  delineamento para misturas binárias poliédricas. Reconhece alguns
  casos de dimensão reduzida, com limite preventivo de 10.000
  combinações para detecção automática por vértices. Para os demais
  casos, solicitar explicitamente um tipo binário. A opção `residuals`
  mantém o gráfico diagnóstico anterior. A aba estática Shiny recebe uma
  rota mínima para a curva binária; os controles completos ficam para
  09F.
- Idiomas pt/en nos rótulos novos; exportação via
  [`mix_export_plot()`](https://wep69.github.io/mixRSMflow/reference/mix_export_plot.md)
  e conversão Plotly opcional. O eixo secundário pode não ser preservado
  pela conversão, portanto `secondary_axis=FALSE` é uma alternativa. Sem
  certificação visual.

## Verificação independente

`python tools/binary_graphics_benchmark_09D.py` executou 32/32
verificações aprovadas usando NumPy e SciPy, incluindo programação
linear para os extremos e regressões equivalentes em duas bases. O
exemplo simulado tem 14 observações, sete níveis com duas repetições,
média verdadeira 2+8x-6x² e erro alternado ±0,1. Resultados: A em \[0,1;
0,7\]; em A=0,4, média 4,24, EP 0,04605662, IC 95% \[4,138630;
4,341370\], IP 95% \[3,971800; 4,508200\], desvio aditivo 0,54 e EP
desse contraste 0,07833495. Com C=0,2 fixado, A+B=0,8. As verificações
independentes não executam código R.

Os testes de regressão em `tests/testthat/test-binary-09D.R` foram
escritos para comparação com [`lm()`](https://rdrr.io/r/stats/lm.html) e
[`predict.lm()`](https://rdrr.io/r/stats/predict.lm.html), verificação
geométrica, construção das dez figuras, exportação PDF, filtragem de
níveis e proteção contra comparações incompatíveis. Não foram executados
por falta de R/Rscript. Os três verificadores estáticos passaram. Os
exemplos de Agronomia, Ciência dos Alimentos e Química Industrial são
simulados. A vinheta v25 foi escrita, não renderizada. A inconsistência
de Cornell identificada em 09C permanece registrada, sem nova
verificação nesta rodada.

## Validação local (R instalado)

Na raiz do código-fonte, instalar dependências, executar
[`devtools::load_all()`](https://devtools.r-lib.org/reference/load_all.html)
e `testthat::test_file("tests/testthat/test-binary-09D.R")`, depois
[`devtools::test()`](https://devtools.r-lib.org/reference/test.html),
[`devtools::build_vignettes()`](https://devtools.r-lib.org/reference/build_vignettes.html)
e
[`devtools::check()`](https://devtools.r-lib.org/reference/check.html).
Inspecionar PDF/SVG e TIFF (300/600 dpi), verificar a complementaridade
dos eixos e a legenda em português/inglês. Com plotly e htmlwidgets
instalados, verificar conversão e HTML; com shiny instalado, testar
arquivo CSV com duas colunas de composição e resposta. Nenhuma dessas
verificações foi executada aqui. O manifesto SHA-256 é independente da
validação estatística.

## Pendências

Regiões curvas, modelos mistos/GLS/Bayes específicos, bandas simultâneas
de contraste, gráficos de otimização e bootstrap binário (09E),
superfícies mistura-processo e Shiny completo (09F), compatibilidade
visual com rsmFlow, execução de testes, renderização e R CMD check.
Nenhuma promoção de release. SCIENTIFIC_PACKAGE_BUILDER, Statistical
Analysis Orchestrator e equation-rendering não estão expostos como
skills instaladas nesta sessão; aplicado fluxo metodológico por
implementação direta e verificação independente, sem alegação de agentes
executados.
