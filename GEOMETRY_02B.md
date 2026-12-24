# Subfase 02B \| mixRSMflow 0.3.0.9002

Base cumulativa: 0.3.0.9001. Cornell (2002), 3 ed., cap. 4, pp. 188–191
(PDF 207–210), equações 4.65–4.70, Tabela 4.13. Inspeção do texto e da
imagem da tabela. Não redistribuir o livro.

## Implementação

- [`mix_faces()`](https://wep69.github.io/mixRSMflow/reference/mix_faces.md)
  enumera faces não vazias por interseções de conjuntos de vértices
  sobre restrições ativas. Identificadores, dimensão afim, vértices e
  média aritmética dos vértices por face. Esta média não é
  necessariamente centro de massa uniforme. Limites de custo
  computacional explícitos.
- [`mix_symmetric_transform()`](https://wep69.github.io/mixRSMflow/reference/mix_symmetric_transform.md)
  implementa a transformação por componente de Cornell. A soma residual
  é distribuída proporcionalmente aos z dos componentes não
  transformados. Se o denominador é zero e o residual é diferente de
  zero, a transformação é indefinida. Políticas error (padrão), drop e
  report, sem reparo automático. B e B’ são calculados sobre o
  delineamento inteiro; não dividir em lotes. O antigo
  `symmetric_simplex` mantém a construção inscrita distinta da
  transformação de Cornell.
- `mix_pseudocomponents(strict=TRUE)` valida a região de origem/destino
  e a soma; nomes são alinhados e entradas inválidas rejeitadas. Default
  FALSE preserva a transformação algébrica para estudos de extrapolação.
- [`mix_spec()`](https://wep69.github.io/mixRSMflow/reference/mix_spec.md)
  normaliza as desigualdades, trata linhas nulas e elimina direções
  idênticas mantendo o limite mais apertado. Não é uma eliminação geral
  de todas as desigualdades redundantes.

## Evidência

Python/NumPy, independentemente de R: 8 componentes (156,555,833)
coincide com p.188; 7 componentes, Eq. 4.65 (172,550,683) diverge de
(172,567,685). A contagem de arestas por posto das normais comuns
confirma a contagem por interseção; investigar CONVRT/CONAEV e
convenções para faces degeneradas, sem declarar erro definitivo no
livro. Casos analíticos tetraedro, segmento e singleton coincidem.
Tabela 4.13: linha 4 requer ajuste manual no livro; transformação
literal não definida. Linha 6 impressa (0.10,0.06,0.30) soma 0.46;
equações dão (0.10,0.60,0.30). O benchmark registra a divergência. Não
houve execução de R, mixexp ou R CMD check.

## Uso

``` r

sp <- mix_spec(c("A","B","C"), lower=c(.1,.2,0), upper=c(.6,.8,.7))
f <- mix_faces(sp, dimensions=0:2)
candidates <- unique(f$centroids)
# Usar candidates em mix_optimal_design(..., candidates=candidates)
# Verificar posto da base e usar uma malha de avaliação apropriada para I-otimalidade.
z <- rbind(c(.75,.125,.125),c(.5,.5,0),c(0,.5,.5))
mix_symmetric_transform(z,sp,c("A","B"),infeasible="report")
```

Próxima subfase 02C: amostragem e malhas viáveis, candidatos em regiões
degeneradas, pontos de verificação e replicação; estudar divergência de
Cornell 4.65 antes de aprovar gate científico.
