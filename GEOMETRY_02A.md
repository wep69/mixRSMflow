# Subfase 02A \| 0.3.0.9001

Base: 0.2.0.9002. Referência primária: Cornell, J. A. (2002),
Experiments with Mixtures, 3 ed., Wiley, capítulos 2 e 4. Consultados
§2.1 (pp. 22–25), §2.15 (pp. 66–69), §4.11 (pp. 182–188, tabelas 4.10 e
4.11), §4.12 (pp. 188–191). PDF não redistribuído.

## Decisões

- Uma região de limites inferiores é coberta por x=L+(T-sum(L))*z, se
  todos os vértices transformados satisfazem as restrições adicionais.
  Caso contrário tenta-se U, x=U-(sum(U)-T)*z. Se nenhum simplex
  completo é viável, usa-se a grade L filtrada e registra-se
  `filtered_L_candidates`; pode faltar posto ou não haver candidatos.
  Não é garantida cobertura da região arbitrária.
- Arestas: dois vértices distintos são adjacentes quando as restrições
  ativas comuns, incluindo a soma, têm posto q-1. Isso exclui diagonais,
  inclusive em regiões de dimensão reduzida. O centro opcional é a média
  dos vértices, não o centroide volumétrico.
- A implementação antiga chamada symmetric simplex era um conjunto axial
  de 2(q-1) pontos. A nova construção é uma alternativa geométrica: SVD
  para o espaço afim, simplex regular escalado a 80% do maior raio
  permitido pelas desigualdades na orientação escolhida, lattice de grau
  2 e centro opcional. Não reproduz a transformação componente a
  componente de Cornell §4.12 (equações 4.66–4.70); ela fica para
  implementação própria. O resultado pode depender da orientação da SVD
  e não é alegado D-ótimo. Para regiões de dimensão reduzida, estimar a
  base de dimensão efetiva é tarefa separada.
- A API pública é preservada, mas os pontos retornados para regiões
  restritas e symmetric_simplex podem mudar deliberadamente. Limite de 1
  milhão de pontos/pares por construção. A enumeração de vértices
  continua combinatória e limitada.

## Evidências

`tools/cornell_geometry_benchmark.py` executado com NumPy: 20 casos, 16
cardinalidades lattice e 4 verificações de vértices/arestas (três
exemplos Cornell e um caso sintético de componente fixo). Os limites
para a tabela 4.10 foram calculados das massas originais divididas por
2,4, evitando arredondamento. Resultados em
`inst/metadata/cornell_geometry_benchmark.json`.

`tests/testthat/test-geometry-02a.R` contém testes de cardinalidade,
L/U, restrições, arestas, dimensões, posto e casos Cornell. Não foram
executados em R. Três verificadores estáticos executados; não substituem
o parser R. Não houve benchmark mixexp, validação visual ou R CMD check.
Skill SCIENTIFIC_PACKAGE_BUILDER indisponível diretamente, conforme
auditoria inicial.

## Próximo

02B: transformação exata da seção 4.12, validação de
pseudocomponentes/nomes, regiões de dimensão reduzida, faces e centros
de faces, testes adicionais contra Cornell. Integração de candidatos
para otimalidade a seguir. Não promovido a release.
