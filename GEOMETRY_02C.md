# Subfase 02C \| mixRSMflow 0.3.0.9003

Base cumulativa 0.3.0.9002. Cornell (2002), seção 4.11, pp. 186–188,
equações 4.64 e 4.65; seção 2.11, pontos de verificação. O livro não é
redistribuído.

- [`mix_candidates()`](https://wep69.github.io/mixRSMflow/reference/mix_candidates.md):
  vértices, segmentos do centro aos vértices, lattice transformado
  quando cabe no orçamento, médias de faces opcionais e hit-and-run no
  espaço afim. Regiões singleton retornam uma composição. As amostras da
  cadeia são correlacionadas e uniformes apenas assintoticamente; a
  malha combinada NÃO é uma amostra de integração uniforme. Não há
  diagnóstico de convergência da cadeia nesta etapa. Regiões curvas não
  são abrangidas pela nova função.
- A geração interna de candidatos usa a função nova para politopos
  dentro do limite de enumeração; para politopos acima do limite,
  conserva a estratégia anterior com aviso explícito. A avaliação de
  I-otimalidade/FDS ainda requer separação da medida de integração,
  prevista na fase 03.
- [`mix_estimability()`](https://wep69.github.io/mixRSMflow/reference/mix_estimability.md):
  posto numérico por SVD de colunas escaladas, número de parâmetros, GL
  residual, condição. Não seleciona automaticamente parâmetros em
  modelos não estimáveis.
- [`mix_design_runs()`](https://wep69.github.io/mixRSMflow/reference/mix_design_runs.md):
  adiciona réplicas independentes e pontos de verificação distintos; IDs
  de composição, repetição, papel e ordem. Restrito a desenhos puros sem
  blocagem ou metadados de processo. A seleção de pontos para validação
  externa é explícita, não automática.

## Evidência

`tools/cornell_candidates_benchmark.py` utiliza enumeração inteira em
escala 20 para os exemplos 4.64 e 4.65 (restrições de grupos disjuntos e
soma total constituem sistema de rede integral) e posto racional exato,
sem tolerância de incidência. Para 4.64: (23,47,34,10,1), coincide. Para
4.65: (172,550,683,412,125,18,1); Euler alternado incluindo a região =
1; as contagens publicadas de arestas e faces 2D são 567 e 685. A
discrepância geométrica está confirmada em três métodos de cálculo, mas
não se determinou a origem nos programas CONVRT/CONAEV. Não se atribui
erro definitivo ao livro. Benchmark analítico de segmento com componente
A fixado em .237: posto 3 para base quadrática de 6 colunas; 10.000
amostras independentes de uma uniforme no segmento, não uma execução do
hit-and-run R. Evidência em
inst/metadata/cornell_candidates_benchmark.json.

## Uso

``` r

sp <- mix_spec(c("A","B","C"), lower=c(.1,.2,0), upper=c(.6,.8,.7))
cand <- mix_candidates(sp, resolution=8, random_n=300, face_dimensions=0:2, seed=12)
mix_estimability(cand, sp)
sp2 <- mix_spec(c("A","B","C"))
d <- mix_design(sp2, "simplex_lattice", degree=2)
d <- mix_design_runs(d, replicates=2, check_points=c(A=1/3,B=1/3,C=1/3), check_replicates=3)
d$data
```

## Gate

Código e testes escritos; R/Rscript ausentes. Verificações estáticas não
equivalem a execução de R. A comparação com mixexp, teste de cadeia,
benchmark de pacote e R CMD check seguem pendentes. A fase 02 encerra a
implementação planejada, não a certificação científica.
