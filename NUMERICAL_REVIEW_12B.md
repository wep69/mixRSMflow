# mixRSMflow 0.13.0.9002 \| Subfase 12B

## Escopo e resultados

- 26 scripts históricos executados em uma cópia isolada. 25 terminaram
  com código zero e um com código 1, reproduzindo a falha histórica do
  biplot 09C. O script de geometria com código zero reporta
  explicitamente divergência. Os 26 registros JSON reexecutados
  concordam estrutural e numericamente com os históricos (comparação com
  tolerância absoluta/relativa 1e-10, independente das tolerâncias
  originais dos testes). Os registros originais permanecem intactos.
- 19/19 verificações independentes novas em Python/NumPy/SciPy. Nenhuma
  execução em R.
- Cornell (2002), p. 188, Eq. 4.65: Qhull em seis coordenadas
  independentes, seguido por verificação das desigualdades e suportes em
  coordenadas inteiras de centésimos, confirma vetor de faces \[172,
  550, 683, 412, 125, 18, 1\], com soma alternada 1 incluindo o
  politopo. O livro informa 172, 567, 685 para as primeiras dimensões. A
  diferença foi corroborada, não explicada por completo; os algoritmos
  originais CONVRT/CONAEV não foram executados. Não se afirma erro
  comprovado do livro.
- Cornell (2002), pp. 501–502, Tabelas 8.17–8.18, Eq. 8.82: centroide
  exato gera erro máximo 0.008321679; coordenadas impressas arredondadas
  geram 0.004408484 e soma 1.001; coordenadas impressas reescaladas à
  soma 1 geram 0.004401586. Ambas variantes arredondadas passam a
  comparação original (atol=0.006, rtol padrão NumPy). O sinal do efeito
  E12 permanece negativo nos três casos, em contraste com a impressão
  positiva. A sensibilidade ao arredondamento explica a divergência dos
  coeficientes, sem provar qual entrada foi empregada pelo autor. O
  benchmark histórico permanece 18/19, com tolerância inalterada.
- Simulação independente de cobertura: 5.000 amostras gaussianas, 15
  observações em cinco composições com três repetições, modelo
  quadrático, 12 GL residuais, média em x=0.4. 999 sorteios condicionais
  gaussianos do contraste por amostra, representando a distribuição
  exata da média reajustada sob bootstrap paramétrico plug-in. Cobertura
  percentil 92.84% (EP Monte Carlo 0.365 ponto percentual); intervalo t
  95.06% (EP 0.306 ponto percentual). Referência limite B infinito para
  percentil 92.6363%; intervalo t exato 95%. Não extrapolar a BCa,
  ótimos, modelos mistos ou ao código R não executado.
- Correção de log-contrastes: log(x_i)-log(x_j) evita transbordamento do
  quociente antes do logaritmo. Mantida a exigência de componentes
  estritamente positivos; não há imputação de zeros. Razões que não
  podem ser representadas em ponto flutuante continuam rejeitadas. Única
  mudança de código estatístico.
- Quatro testes R escritos: log-contrastes em valores positivos
  subnormais e unidades, posto deficiente, regiões
  degeneradas/estreitas, ótimo de fronteira. Ainda NOT_RUN. A matriz de
  teste contém 147 blocos em 38 arquivos, 80 funções com chamadas
  diretas (cobertura textual).

## Reproduzir localmente

No diretório raiz da fonte, com Python, NumPy, SciPy e as dependências
dos benchmarks históricos instaladas:

``` sh
python tools/replay_benchmarks_12B.py evidence_replay_new
python tools/numerical_review_12B.py
```

O primeiro comando retorna código não zero enquanto o benchmark
histórico do biplot divergir. O resultado científico de cada registro
deve ser inspecionado também quando o código de saída é zero. Os
registros desta execução estão em `validation/12B/`, os índices em
`inst/metadata/benchmark_replay_12B.*`, o resultado novo em
`inst/metadata/numerical_review_12B.json`, e as pendências atualizadas
em `inst/metadata/open_gates_12B.csv`.

Em R, a partir do diretório raiz da fonte, após instalar dependências:
[`devtools::load_all(); testthat::test_local(filter="numerical-12B")`](https://devtools.r-lib.org/reference/load_all.html).
Em seguida execute a suíte integral e os perfis de validação anteriores.
Não trate skips como aprovação. A execução e os diagnósticos de R, a
validação em Windows 11, a cobertura mais ampla, os direitos de
redistribuição dos dados de Cornell, a compatibilidade rsmFlow e as
demais pendências continuam abertas.

Não houve execução direta de skills científicas específicas. Nenhuma
nova dependência obrigatória R.
