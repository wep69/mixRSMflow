# Auditoria científica e roteiro de atualização, 10/12/2026

Versão de desenvolvimento: 0.2.0.9001. Base: ZIP fornecido, 0.1.0.9000.
API e autoria preservadas. Não houve execução de R ou Rscript. O
SCIENTIFIC_PACKAGE_BUILDER não estava disponível como skill executável;
adotou-se o fluxo recuperado de gates cumulativos com evidência
explícita. A comparação exata de interfaces com a versão atual de
rsmFlow depende do código-fonte dessa versão.

## Evidência bibliográfica e mapa provisório

Cornell, J. A. (2002). Experiments with Mixtures: Designs, Models, and
the Analysis of Mixture Data. 3rd ed. Wiley. DOI 10.1002/9781118204221.
Sumário editorial:
<https://www.wiley-vch.de/en?isbn=9780471393672&option=com_eshop&view=product>
. O texto integral não foi recuperado; a documentação original menciona
um excerto anterior de 12 páginas, mas o excerto em si não foi
localizado. Mapeamento abaixo baseado no sumário, nos requisitos do
usuário e no código, não em leitura integral. As técnicas específicas
não são atribuídas a uma seção não inspecionada.

| Capítulo | Tema (tradução resumida) | API existente / planejada | Gate |
|----|----|----|----|
| 1 | Introdução | mix_spec, mix_demo_data | exemplos agrícolas |
| 2 | Mistura no simplex inteiro | mix_design, mix_basis, mix_fit | comparação SLD/SCD |
| 3 | Coordenadas independentes | mix_transform, mix_inverse_transform, mix_pseudocomponents, mix_reparameterize | equivalências numéricas |
| 4 | Restrições múltiplas | mix_vertices, mix_region, mix_optimal_design, mix_categorized_design | regiões estreitas, igualdade, mistura de misturas |
| 5 | Análise | mix_anova, mix_diagnose, mix_compare, mix_reduce, mix_effects, mix_bootstrap | exemplos numéricos |
| 6 | Modelos alternativos | mix_basis: slack, Cox, Becker, inversos, razões, GBM | equações primárias, domínios e parametrização |
| 7 | Variáveis de processo | mix_design, mix_basis, mix_fit_mixed, mix_fit_gls | hierarquia, parcelas subdivididas e quantidade |
| 8 | Tópicos adicionais | mix_multiopt, mix_biplot, mix_optimize, mix_optimum_ci | correspondência específica ao texto pendente |
| 9 | Álgebra matricial, mínimos quadrados, ANOVA | mix_basis, mix_diagnose, mix_anova | QR, posto, invariantes |
| 10 | Dados com soluções parciais | testes e exemplos | livro integral e permissão de uso |

## Ecossistema de software (consultado 10/12/2026)

| Pacote | Versão consultada | Funções verificadas | Uso de referência |
|----|----|----|----|
| mixexp | 1.2.7.1, arquivado em 10/04/2026 | SLD, SCD, Xvert, crvtave, MixModel, EffPlot, ModelEff, MixturePlot, ModelPlot | comparador histórico, sem dependência obrigatória |
| AlgDesign | 1.2.1.2 | gen.mixture, optFederov, optBlock | D/A/I, blocagem |
| skpr | 1.9.2 | gen_design, get_optimality | delineamentos ótimos e hierárquicos |
| OptimalDesign | 1.0.3 | od_REX, optcrit, effbound | critérios ótimos e limites |
| rsm | 2.10.6 | rsm, ccd, bbd | referência de fluxo RSM convencional, não geometria de simplex |

Fontes: <https://cran.r-project.org/package=mixexp> ;
<https://cran.r-project.org/src/contrib/Archive/mixexp/> ;
<https://search.r-project.org/CRAN/refmans/mixexp/html/00Index.html> ;
<https://cran.r-project.org/web/packages/AlgDesign/refman/AlgDesign.html>
; <https://cran.r-project.org/web/packages/skpr/refman/skpr.html> ;
<https://cran.r-project.org/web/packages/OptimalDesign/refman/OptimalDesign.html>
; <https://cran.r-project.org/web/packages/rsm/refman/rsm.html> .
Versões são as exibidas nas páginas consultadas, sem execução dos
pacotes. Lawson, J.; Willden, C. (2016). Mixture Experiments in R Using
mixexp. Journal of Statistical Software, 72(2), 1–20. DOI
10.18637/jss.v072.c02. Lenth, R. V. (2009). Response-Surface Methods in
R, Using rsm. Journal of Statistical Software, 32(7), 1–17. DOI
10.18637/jss.v032.i07.

## Implementação desta versão

- P0: R/inference.R: ANOVA consistente com o espaço coluna da matriz
  (total centrado quando contém a constante, não centrado caso
  contrário); pesos, offset, graus de liberdade, falta de ajuste;
  PRESS/R2 predito indisponíveis quando inadmissíveis; matriz chapéu
  opcional no espaço ponderado, distância de Cook restrita a LM, resíduo
  padronizado.
- P0: R/fit.R, R/basis.R, R/spec.R, R/utils.R, R/predict-effects.R:
  validação de entradas; covariância por QR; matriz de processo
  invariável à ordem/tamanho do lote de previsão; offsets conhecidos na
  predição; falha explícita para situações não suportadas.
- P0: R/multiresponse.R: metas/limites/pesos verificados; restrições
  unilaterais; desabilidade zero exata; jamais escolher candidato
  inviável quando todos têm valor zero; recusar regiões distintas e
  processo/offset não definidos. R/optimization.R: preservar termos
  selecionados, limitar tentativas GA e recusar bootstrap antigo para
  pesos/offset.
- P1: R/bootstrap.R: reamostragem residual, paramétrica e de pares para
  LM gaussiano independente; percentil, BCa para estimandos suaves sob
  pares; sementes por réplica, registro de falha, PSOCK opcional;
  coeficientes, médias preditas, ótimo em candidatos finitos. BCa não
  calculado para ótimos, onde a regularidade pode falhar. Bootstrap de
  pares não substitui a análise de blocos ou parcelas subdivididas.
- P1: R/plotting.R: intervalos de coeficientes, trace com IC pontual,
  escala total correta e máscara da região antes da predição ternária.
  R/reporting.R: rótulos de coeficientes preservados em relatórios.
  inst/examples/agronomic-mixtures.R: dois exemplos sintéticos
  (substrato; mistura e dose). Vignette v12 e sete casos testthat novos,
  não executados.

## Plano de desenvolvimento e gates

| Subfase | Prioridade | Entrega / critério de aceitação |
|----|----|----|
| 01A–01C | P0 | inventário; fontes; correções prioritárias; três verificadores estáticos |
| 02A–02C | P0 | geometria, simplex, restrições, vértices, amostragem em dimensão efetiva; igualdade e comparação SLD/SCD |
| 03A–03C | P0 | D/A/G/I, FDS/VDG, VIF generalizado, matriz de informação normalizada, benchmark sobre a mesma medida regional |
| 04A–04C | P0 | Scheffe, modelos alternativos, Cox/Becker e seleção hierárquica; gates de equivalência e fontes primárias |
| 05A–05C | P0 | processo, mistura-quantidade e mistura de misturas; blocos, componentes de variância e inferência por estrato |
| 06A–06C | P1 | efeitos Cox/Piepel, escalas e derivadas direcionais, bandas simultâneas |
| 07A–07C | P1 | otimização contínua multistart e restrita; Pareto, perda, ideal, custo, overlay |
| 08A–08C | P1 | bootstrap dependente, multiresponse emparelhado, probabilidade de especificações, MC error, mapas |
| 09A–09C | P1 | figuras ternárias/3D, tetraedro, fatiamento, isosuperfícies, PT/EN e dados da figura |
| 10A–10C | P1 | mix_table, T01–Txx, Word/LaTeX/Excel, formatos editáveis, validação visual |
| 11A–11C | P1 | casos agrícolas, vinhetas, referências, site pkgdown; benchmarks independentes |
| 12–14 | P0 | instalação, R CMD check, validação local Windows, gates científicos e auditoria de release 1.0.0 |

Gates operacionais adotados: G01 escopo; G02 estado da arte; G03
arquitetura/API; G04 implementação; G05 correção matemática; G06
adequação estatística; G07 testes; G08 benchmarks/dados; G09
visualizações; G10 documentação; G11 dependências; G12 execução R; G13
reprodutibilidade; G14 integridade/release. A numeração é uma
consolidação operacional, não uma transcrição literal da skill
indisponível. Nenhum gate que dependa de R executado pode ser aprovado
neste ambiente.

## Limitações explícitas

O pacote ainda não tem validação numérica contra o livro, nem contra
mixexp. O mapa do livro é provisório. O bootstrap novo não cobre GLM,
efeitos aleatórios, respostas correlacionadas, bandas simultâneas ou
probabilidade de atender especificações. A antiga opção parametric de
mix_optimum_ci é simulação de coeficientes, não refit paramétrico;
preferir mix_bootstrap para o refit. As otimizações existentes são
aproximadas e baseadas em candidatos/GA; não há certificado de ótimo
global. FDS da base existente usa um conjunto de avaliação empírico e
precisa de auditoria de medida regional. Os efeitos Piepel/Cox e as
bases alternativas exigem confirmação das fórmulas de referência;
isosuperfícies, slicing e exportação padronizada de tabelas são
pendentes. A estrutura do rsmFlow atual ainda precisa ser comparada
diretamente; não há declaração de equivalência de API. Testes, exemplos,
PSOCK e figuras não executados no ambiente atual.
