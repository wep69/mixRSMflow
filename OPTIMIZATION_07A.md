# Subfase 07A \| mixRSMflow 0.8.0.9001

**Escopo:** otimização individual restrita, refinamento contínuo e
custo. Implementação cumulativa sobre 0.7.0.9003. Referência motivadora:
Cornell (2002), seção 1.1 e seção 8.13 (formulação com limites de
desempenho); algoritmo e objetivo econômico são extensões, não
transcrição do livro.

## Alterações

- [`mix_optimize()`](https://wep69.github.io/mixRSMflow/reference/mix_optimize.md)
  conserva os três métodos públicos. `grid` usa suporte finito, `ga` usa
  recombinação convexa e elitismo, e `hybrid` usa malha, múltiplos
  pontos de partida e refinamento contínuo ao longo de cordas viáveis.
  Usa direções entre âncoras e suas diferenças, com busca unidimensional
  e cruzamentos delimitados por sinais. A restauração de viabilidade
  minimiza a violação quando não há candidato inicial que satisfaça os
  limites de resposta.
- Objetivos de maximização, minimização, alvo e custo; limites
  inferiores/superiores da resposta média, composição validada no
  resultado e tolerâncias explícitas. Não há certificação global. Ilhas
  estreitas podem ser perdidas; ausência de candidato não prova
  inviabilidade.
- Custos finitos, não negativos e nomeados, na mesma moeda/unidade
  física. Custo = quantidade × soma(custo unitário × proporção / total).
  Para
  [`mix_fit_amount()`](https://wep69.github.io/mixRSMflow/reference/mix_fit_amount.md)
  a quantidade padrão é o nível fixo do processo e não se aceita
  quantidade incompatível.
- Configurações fixas de processo (medianas por padrão, dentro das
  amplitudes observadas), offset explícito, semente preservada,
  diagnóstico por início e histórico de melhoria. Intervalo de confiança
  para a média no ponto selecionado, não para a localização ótima; não
  corrige a seleção pelo próprio modelo. A região quase ótima é um
  conjunto amostrado, não região contínua.
- O módulo antigo
  [`mix_optimum_ci()`](https://wep69.github.io/mixRSMflow/reference/mix_optimum_ci.md)
  recusa restrições de resposta, objetivos econômicos e offsets
  explícitos até que a reotimização correspondente seja implementada;
  para casos suportados conserva o nível de processo selecionado.
  Atualização da ajuda e relatório de custo.
- Corrigida declaração histórica de certificação de execução em
  `inst/METHOD_GATES.md` para não atribuir validação local ao snapshot
  modificado.

## Evidência independente

`tools/optimization_benchmark_07A.py` (NumPy/SciPy) resolve problemas de
referência com programação linear, SLSQP e busca de raízes; 22/22
verificações matemáticas aprovadas. Isso não executa nem certifica o
algoritmo R. Resultados em
`inst/metadata/optimization_benchmark_07A.json`.

Caso de custo: resposta 4A+10B+7C, custos unitários (1,3,4), quantidade
2, resposta mínima 8. Solução global de referência por LP: (1/3,2/3,0),
custo 14/3, resposta 8. Invariância a total 100. Máximo quadrático
interno: (0,27;0,31;0,42), resposta 10. Caso com componente fixo:
(0,20;0,45;0,35), resposta 7,75.

## Exemplos e validação

`inst/examples/economic-mixtures.R`: substratos, farinhas e
revestimentos, com custos e dados simulados.
`vignettes/v16-constrained-optimization.Rmd`: exemplo reproduzível.
`tests/testthat/test-optimization-07A.R`: custo, alvo de igualdade,
busca híbrida, RNG, dose e verificações de erro. Os testes R, exemplos,
renderização, comparações externas e R CMD check estão NOT_RUN porque
não há R/Rscript neste ambiente. A skill SCIENTIFIC_PACKAGE_BUILDER não
está no catálogo acessível; o protocolo cumulativo foi seguido
metodologicamente, sem execução direta.
